import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// While collection is off Crashlytics keeps reports on the device and uploads them once it is turned on again.
/// `deleteUnsentReports` only takes effect at launch, before collection is enabled, so collection must only be
/// re-enabled at launch.
Future<void> applyCrashReporting(bool userEnabled) async {
  final crashlytics = FirebaseCrashlytics.instance;
  final enabled = kReleaseMode && userEnabled;

  if (!enabled) await crashlytics.setCrashlyticsCollectionEnabled(false);
  await crashlytics.deleteUnsentReports();
  if (enabled) await crashlytics.setCrashlyticsCollectionEnabled(true);
}
