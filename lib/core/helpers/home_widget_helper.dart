import 'dart:io';

import 'package:flutter/services.dart';

/// Asks iOS to refresh the Home and Lock Screen widgets (ios/TautulliWidgets).
///
/// The widget fetches activity itself on a 15 minute timeline; this makes it
/// catch up as soon as the app sees the streams change. Only a change is
/// passed on, because each reload makes the widget call Tautulli again and the
/// app may refresh activity every few seconds.
class HomeWidgetHelper {
  static const _channel = MethodChannel('com.tautulli.tautulli_remote/home_widget');
  static String? _lastSignature;

  /// [signature] identifies what the widget shows: which streams are running
  /// on which server, and whether each is playing or paused. The widgets are
  /// reloaded only when it differs from the last one passed.
  static Future<void> reloadIfChanged(String signature) async {
    if (!Platform.isIOS) return;
    if (signature == _lastSignature) return;
    _lastSignature = signature;

    try {
      await _channel.invokeMethod<void>('reloadAll');
    } on PlatformException {
      // Widgets are a nicety; a failure here must never affect activity.
    } on MissingPluginException {
      // Running without the native side, as in tests.
    }
  }
}
