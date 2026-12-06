import 'dart:async';

import 'package:flutter/widgets.dart';

import '../global_keys/global_keys.dart';

/// Completes once the app's Navigator is mounted, which at launch is a few
/// frames after the settings load.
///
/// Only waits on frames that happen anyway, so it costs nothing while the
/// settings have not loaded.
Future<void> navigatorReady() {
  if (navigatorKey.currentState != null) return Future.value();

  final completer = Completer<void>();
  WidgetsBinding.instance.addPostFrameCallback((_) => completer.complete(navigatorReady()));
  return completer.future;
}
