import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:quiver/strings.dart';

import '../../../../translations/locale_keys.g.dart';
import '../../../logging/domain/usecases/logging.dart';
import '../../domain/entities/push_status.dart';
import '../../domain/usecases/push.dart';

part 'push_sub_event.dart';
part 'push_sub_state.dart';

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
    on<PushSubCheck>(
      (event, emit) => _onPushSubCheck(event, emit),
    );
  }

  void _onPushSubCheck(
    PushSubCheck event,
    Emitter<PushSubState> emit,
  ) async {
    final bool isSubscribed;
    try {
      isSubscribed = await push.isSubscribed;
    } catch (e) {
      // The permission lookup is a platform call, and this check runs on every
      // resume. Uncaught, a failure reaches the global handler and is booked as
      // a fatal crash each time, so the last answer stays on screen instead of
      // a "no permission" warning for what may be a passing failure. The token
      // read after it is different: it folds its own failures, a failed mint
      // included, into pushDisabled, which does show the warning. That is
      // deliberate, since a device that cannot get a token, such as one without
      // Google Play services, can never be notified.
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
    final String token = await push.token;

    // Also runs on every resume, so an answer that has not changed is not logged
    // again.
    if (isSubscribed && isNotBlank(token) && token != pushDisabled) {
      if (state is! PushSubSuccess) {
        logging.info('Notifications :: This device is registered to receive notifications');
      }

      emit(
        PushSubSuccess(),
      );
    } else if (!isSubscribed) {
      if (state is! PushSubFailure) {
        logging.warning(
          'Notifications :: This device is not registered to receive notifications, '
          'notification permission or consent may be missing',
        );
      }

      emit(
        PushSubFailure(
          title: LocaleKeys.notifications_error_registration_title.tr(),
          message: LocaleKeys.notifications_error_registration_message.tr(),
        ),
      );
    } else {
      logging.error('Notifications :: Subscribed but no usable push token was returned');

      emit(
        PushSubFailure(
          title: LocaleKeys.notifications_error_unexpected_title.tr(),
          message: LocaleKeys.notifications_error_unexpected_message.tr(),
        ),
      );
    }
  }
}
