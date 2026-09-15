import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;

import '../../../../core/error/exception.dart';
import '../../../../core/network_info/network_info.dart';
import '../../../logging/domain/usecases/logging.dart';
import '../../../settings/domain/usecases/settings.dart';
import '../../domain/entities/push_status.dart';

/// Hex characters of the token digest that identify a device to the relay.
///
/// Sixteen to match the relay, which uses this same prefix for both its
/// request logs and its usage dataset, so one value ties the two together.
const int relayDeviceIdLength = 16;

/// The relay that carries notifications from a Tautulli server to this device.
const String pushRelayUrl = 'https://relay.tautulliremote.com';

/// Relay lookups are only ever used to render status, so they must fail fast:
/// without a bound the diagnostics page waits forever on an unreachable relay.
const Duration _relayTimeout = Duration(seconds: 10);

abstract class PushDataSource {
  /// Disables or enables push notifications.
  Future<void> optIn(bool value);

  /// Grants or revokes consent based on the provided boolean.
  Future<void> grantConsent(bool value);

  /// Returns `true` if the user has consented to receiving notifications.
  Future<bool> get hasConsented;

  /// Returns `true` if the OS has granted notification permission.
  Future<bool> get hasNotificationPermission;

  /// Returns `true` if push notifications are enabled.
  Future<bool> get isOptedIn;

  /// Checks if the push relay is reachable.
  Future<PushHealth> get isReachable;

  /// Indicates if this device can currently receive notifications.
  Future<bool> get isSubscribed;

  /// Requests notification permission from the OS.
  Future<bool> requestPermission();

  /// The relay's current fair-use limit.
  Future<PushLimits> get limits;

  /// Provides the identifier the relay knows this device by.
  Future<String> get relayDeviceId;

  /// Provides this device's consumption of the fair use allowance.
  Future<PushUsage> get usage;

  /// Provides the push token used to register this device with a Tautulli server.
  ///
  /// Throws [PushTokenUnavailableException] when the token cannot be
  /// determined, rather than returning [pushDisabled].
  Future<String> get tokenForRegistration;

  /// Provides the push token used to address this device.
  ///
  /// Returns `'push-disabled'` when a token is unavailable, which includes
  /// consent not given and notification permission not granted.
  Future<String> get token;
}

class PushDataSourceImpl implements PushDataSource {
  final http.Client client;
  final FirebaseMessaging messaging;
  final NetworkInfo networkInfo;
  final Settings settings;
  final Logging logging;

  PushDataSourceImpl({
    required this.client,
    required this.messaging,
    required this.networkInfo,
    required this.settings,
    required this.logging,
  });

  @override
  Future<void> optIn(bool value) async {
    if (value) {
      await messaging.setAutoInitEnabled(true);
      try {
        // Only to mint the token eagerly; the value is read back by [token] when
        // it is wanted. Bounded and swallowed because a stalled or failed mint
        // here is transient, and letting it throw would turn it into an opt-out.
        await messaging.getToken().timeout(_relayTimeout);
      } catch (_) {}
    } else {
      // Deleting the token is the only way to stop delivery outright. Nothing
      // re-registers afterwards: every server keeps the token it was given, and
      // the relay answers 410 for it on the next send, which is what clears the
      // device on the Tautulli side.
      await messaging.setAutoInitEnabled(false);
      // Bounded like the mint, but deliberately not swallowed: the caller has to
      // learn that the token outlived the attempt so it can put consent back,
      // rather than record a revocation that did not happen.
      await messaging.deleteToken().timeout(_relayTimeout);
    }
  }

  @override
  Future<void> grantConsent(bool value) async {
    // Recorded here rather than only by the bloc so that consent is durable
    // before a token is ever minted: `token` refuses to hand one out until
    // this is set, and registration reads it straight afterwards.
    await settings.setNotificationsConsented(value);
    await messaging.setAutoInitEnabled(value);
  }

  @override
  Future<bool> get hasConsented async {
    return settings.getNotificationsConsented();
  }

  @override
  Future<bool> get hasNotificationPermission async {
    final notificationSettings = await messaging.getNotificationSettings();
    return notificationSettings.authorizationStatus == AuthorizationStatus.authorized ||
        notificationSettings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Both callers want the same endpoint on the same bound; kept in one place so
  /// the URL and the timeout cannot drift apart.
  Future<http.Response> _getHealth() =>
      client.get(Uri.parse('$pushRelayUrl/v1/health')).timeout(_relayTimeout);

  @override
  Future<PushHealth> get isReachable async {
    if (!await networkInfo.isConnected) return PushHealth.offline;

    try {
      final response = await _getHealth();
      return response.statusCode < 400 ? PushHealth.reachable : PushHealth.unreachable;
    } catch (_) {
      return PushHealth.unreachable;
    }
  }

  @override
  Future<bool> get isSubscribed async {
    if (!await hasNotificationPermission) return false;
    if (!await isOptedIn) return false;

    return await token != pushDisabled;
  }

  @override
  Future<bool> get isOptedIn async {
    return messaging.isAutoInitEnabled;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final notificationSettings = await messaging.requestPermission();
      return notificationSettings.authorizationStatus == AuthorizationStatus.authorized ||
          notificationSettings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      // iOS can answer with an error instead of a decision. Treated as a denial so it neither skips
      // launch setup nor revokes consent, and recorded with the current permission status because the
      // cause is unknown and the status shows whether the device can still receive notifications.
      // The status goes in the message rather than `reason`, which the plugin stores as a custom key
      // that sticks to every later report in the session.
      final stack = StackTrace.current;
      final status = await messaging.getNotificationSettings().then(
        (settings) => settings.authorizationStatus.name,
        onError: (Object _) => 'unavailable',
      );
      logging.warning('Notifications :: Unable to request notification permission, status is $status [$e]');
      FirebaseCrashlytics.instance.recordError(
        '$e (requesting notification permission, status: $status)',
        stack,
        fatal: false,
      );
      return false;
    }
  }

  @override
  Future<PushLimits> get limits async {
    try {
      final response = await _getHealth();
      if (response.statusCode >= 400) return const PushLimits.unknown();

      final rateLimits = json.decode(response.body)['rateLimits'];
      if (rateLimits is! Map) return const PushLimits.unknown();

      return PushLimits(
        maximum: rateLimits['maximum'] is int ? rateLimits['maximum'] as int : null,
      );
    } catch (_) {
      return const PushLimits.unknown();
    }
  }

  @override
  Future<String> get relayDeviceId async {
    final deviceToken = await token;
    if (deviceToken == pushDisabled) return pushDisabled;

    // The same digest the relay derives, so a user can quote this instead of
    // the token, which is a bearer credential and must not leave the device.
    return sha256.convert(utf8.encode(deviceToken)).toString().substring(0, relayDeviceIdLength);
  }

  @override
  Future<PushUsage> get usage async {
    // Consumption is counted against the push token, so without one there is
    // nothing to ask about and no token to hand over.
    final deviceToken = await token;
    if (deviceToken == pushDisabled) return const PushUsage.unknown();

    try {
      final response = await client
          .post(
            Uri.parse('$pushRelayUrl/v1/quota'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'token': deviceToken}),
          )
          .timeout(_relayTimeout);
      if (response.statusCode >= 400) return const PushUsage.unknown();

      final rateLimits = json.decode(response.body)['rateLimits'];
      if (rateLimits is! Map) return const PushUsage.unknown();

      return PushUsage(
        used: rateLimits['used'] is int ? rateLimits['used'] as int : null,
        resetsAt: DateTime.tryParse('${rateLimits['resetsAt']}'),
      );
    } catch (_) {
      return const PushUsage.unknown();
    }
  }

  @override
  Future<String> get token async {
    // Without consent there must be no token: asking for one re-creates the
    // registration the user just revoked, and handing it to a Tautulli server
    // would start notifications again behind their back.
    if (!await hasConsented) return pushDisabled;

    try {
      // Without OS permission nothing can be shown, so there is no useful token
      // even though FCM will still mint one. Gated here as well as in
      // [tokenForRegistration] so that what is recorded as registered is what a
      // server was actually sent; inside the try because the permission lookup
      // can fail and this getter is contracted not to throw.
      if (!await hasNotificationPermission) return pushDisabled;

      // Minting a token reaches out to FCM, which can stall on a network that
      // blocks it; bounded so status screens and registration cannot hang.
      final token = await messaging.getToken().timeout(_relayTimeout);
      if (token != null && token.isNotEmpty) {
        return token;
      }
      return pushDisabled;
    } catch (_) {
      return pushDisabled;
    }
  }

  @override
  Future<String> get tokenForRegistration async {
    // Notifications being switched off is a real answer, and the server is told
    // so. Anything else - a timeout, an FCM error, a token that never arrives -
    // is transient, and recording [pushDisabled] for it would tell the server to
    // stop notifying a device that is still expecting notifications, with
    // nothing in the app to show that it happened.
    if (!await hasConsented) return pushDisabled;
    if (!await hasNotificationPermission) return pushDisabled;

    // Past those two gates [token] can only report the sentinel for a mint that
    // failed, which is the transient case this throws for. Delegating keeps one
    // mint in the file rather than two that can drift apart.
    final minted = await token;
    if (minted == pushDisabled) throw PushTokenUnavailableException();
    return minted;
  }
}
