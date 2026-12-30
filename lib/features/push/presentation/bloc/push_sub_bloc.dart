import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../../../logging/domain/usecases/logging.dart';
import '../../domain/entities/push_status.dart';
import '../../domain/usecases/push.dart';

part 'push_sub_event.dart';
part 'push_sub_state.dart';

const Duration _tokenRetryDelay = Duration(seconds: 5);

class PushSubBloc extends Bloc<PushSubEvent, PushSubState> {
  final Logging logging;
  final Push push;

  /// Set once a failed permission lookup has been reported. The bloc lives for
  /// the whole launch, so a lookup that keeps failing on every resume is logged
  /// and sent to Crashlytics once per launch rather than once per resume.
  bool _lookupFailureReported = false;

  PushSubBloc({
    required this.logging,
    required this.push,
  }) : super(PushSubInitial()) {
    on<PushSubCheck>(_onPushSubCheck, transformer: restartable());
  }

  Future<void> _onPushSubCheck(
    PushSubCheck event,
    Emitter<PushSubState> emit,
  ) async {
    // Missing consent has a warning of its own.
    if (!await push.hasConsented) return emit(PushSubInitial());

    final bool hasPermission;
    try {
      hasPermission = await push.hasNotificationPermission;
    } catch (e) {
      // The permission lookup is a platform call, and this check runs on every
      // resume. Uncaught, a failure reaches the global handler and is booked as
      // a fatal crash each time, so the last answer stays on screen instead of
      // a "no permission" warning for what may be a passing failure.
      if (!_lookupFailureReported) {
        _lookupFailureReported = true;
        final stack = StackTrace.current;
        logging.warning('Notifications :: Unable to read the notification permission [$e]');
        FirebaseCrashlytics.instance.recordError(
          '$e (reading the notification permission for the settings warning)',
          stack,
          fatal: false,
        );
      }
      return;
    }

    // Also runs on every resume, so an answer that has not changed is not logged
    // again.
    if (!hasPermission) {
      if (state is! PushSubPermissionFailure) {
        logging.warning('Notifications :: The notification permission is off, this device cannot show notifications');
      }

      return emit(PushSubPermissionFailure());
    }

    // The token can take a while, and this warning is no longer true.
    if (state is PushSubPermissionFailure) emit(PushSubInitial());

    // A lookup that is refused at once gets a second try: iOS has no token until
    // Apple has answered, a moment after consent is given, and Android fails
    // while the phone is still connecting. One that timed out waited long enough.
    final retryWindow = Timer(_tokenRetryDelay, () {});
    var hasToken = await push.token != pushDisabled;
    if (!hasToken && retryWindow.isActive) {
      await Future.delayed(_tokenRetryDelay);
      if (emit.isDone) return;
      hasToken = await push.token != pushDisabled;
    }
    retryWindow.cancel();
    if (emit.isDone) return;

    if (hasToken) {
      if (state is! PushSubSuccess) {
        logging.info('Notifications :: This device is registered to receive notifications');
      }

      emit(PushSubSuccess());
    } else {
      if (state is! PushSubTokenFailure) {
        logging.warning(
          'Notifications :: This device is not registered to receive notifications, no push token was issued',
        );
      }

      emit(PushSubTokenFailure());
    }
  }
}
