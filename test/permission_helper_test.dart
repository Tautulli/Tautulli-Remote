import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tautulli_remote/core/helpers/permission_helper.dart';

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

const _running = 'A request for permissions is already running, please wait for it to finish';

void main() {
  void mock(WidgetTester tester, Future<Object?> Function() request) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_permissions, (_) => request());
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_permissions, null));
  }

  for (final code in ['ERROR_ALREADY_REQUESTING_PERMISSIONS', 'PermissionHandler.PermissionManager']) {
    testWidgets('a second request does nothing while the prompt is open ($code)', (tester) async {
      final prompt = Completer<Map<int, int>>();
      var calls = 0;
      mock(tester, () async {
        if (calls++ == 0) return prompt.future;
        throw PlatformException(code: code, message: _running);
      });

      final first = PermissionHelper.requestNotification();
      expect(await PermissionHelper.requestNotification(), isNull);

      prompt.complete({Permission.notification.value: 1});
      expect(await first, PermissionStatus.granted);
    });
  }

  testWidgets('a prompt that Android cancels does not block the next request', (tester) async {
    var calls = 0;
    mock(tester, () async {
      // The plugin never answers a cancelled request, but accepts new ones.
      if (calls++ == 0) return Completer<Map<int, int>>().future;
      return {Permission.notification.value: 1};
    });

    unawaited(PermissionHelper.requestNotification());
    expect(await PermissionHelper.requestNotification(), PermissionStatus.granted);
  });

  testWidgets('other Android errors with the same code are still thrown', (tester) async {
    mock(
      tester,
      () => throw PlatformException(
        code: 'PermissionHandler.PermissionManager',
        message: 'Unable to detect current Android Activity.',
      ),
    );

    await expectLater(PermissionHelper.requestNotification(), throwsA(isA<PlatformException>()));
  });
}
