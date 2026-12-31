import 'dart:async';
import 'dart:io';

import 'package:app_version_update/app_version_update.dart';
import 'package:dartz/dartz.dart' as dartz;
import 'package:f_logs/f_logs.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:quick_actions/quick_actions.dart';

import 'app_framework.dart';
import 'core/database/data/models/server_model.dart';
import 'core/error/failure.dart';
import 'core/global_keys/global_keys.dart';
import 'core/helpers/navigator_helper.dart';
import 'core/helpers/notification_helper.dart';
import 'core/helpers/quick_actions_helper.dart';
import 'core/package_information/package_information.dart';
import 'core/requirements/tautulli_version.dart';
import 'core/types/app_style.dart';
import 'dependency_injection.dart' as di;
import 'features/announcements/presentation/bloc/announcements_bloc.dart';
import 'features/history/presentation/pages/material/material_style_history_page.dart';
import 'features/logging/domain/usecases/logging.dart';
import 'features/push/domain/entities/push_status.dart';
import 'features/push/domain/usecases/push.dart';
import 'features/push/presentation/bloc/push_health_bloc.dart';
import 'features/push/presentation/bloc/push_privacy_bloc.dart';
import 'features/push/presentation/bloc/push_sub_bloc.dart';
import 'features/recently_added/presentation/pages/material/material_style_recently_added_page.dart';
import 'features/settings/data/models/register_device_model.dart';
import 'features/settings/domain/usecases/settings.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';

class TautulliRemote extends StatefulWidget {
  const TautulliRemote({super.key});

  @override
  TautulliRemoteState createState() => TautulliRemoteState();
}

class TautulliRemoteState extends State<TautulliRemote> with WidgetsBindingObserver {
  Future<void>? _registrationInFlight;

  /// Completes when the launch-time registration checks end, whether or not
  /// they succeed, so a resume can wait for them without picking up their error.
  final Completer<void> _launchChecksDone = Completer<void>();

  /// Set once the delayed launch check of the settings warning has run. A resume
  /// reported before then leaves the warning to that check, which first gives
  /// messaging time to hand back a token.
  bool _initialSubCheckDone = false;

  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const SettingsLoad());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      initializeQuickActions(const QuickActions());
    });
    initializePush();
    initializeFLogConfiguration();
    checkForAppUpdate();
    // Resumes are watched from the start, so a permission switched while the
    // launch checks run (tens of seconds behind an unreachable server) is not
    // missed. Their registration check waits for the launch checks, so the two
    // never register the same server at once.
    WidgetsBinding.instance.addObserver(this);
    checkLaunchRegistration().whenComplete(_launchChecksDone.complete);

    context.read<PushPrivacyBloc>().add(PushPrivacyCheck());
    // Delay the subscription check on app start to give messaging time to
    // finish initialising and hand back a token.
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      _initialSubCheckDone = true;
      context.read<PushSubBloc>().add(PushSubCheck());
    });
    context.read<AnnouncementsBloc>().add(AnnouncementsFetch());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state != AppLifecycleState.resumed) return;

    // The notification permission can be switched in the OS settings while the
    // app is in the background, and nothing reports it: re-read it for the
    // settings warning, and for every server's registration.
    if (_initialSubCheckDone) context.read<PushSubBloc>().add(PushSubCheck());
    _launchChecksDone.future.then((_) {
      if (mounted) checkIfPushTokenChanged();
    });
  }

  Future<void> initializePush() async {
    if (!mounted) return;

    final messaging = di.sl<FirebaseMessaging>();

    // Nothing is requested until the user has accepted the data privacy notice,
    // which is what the wizard and the privacy page ask for.
    if (di.sl<Settings>().getNotificationsConsented()) {
      await di.sl<Push>().requestPermission();
      await messaging.setAutoInitEnabled(true);
    }

    // A notification tapped while the app was terminated is waiting here.
    if (Platform.isIOS) {
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        await _handleRemoteMessage(initialMessage);
      }

      FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessage);

      // Android builds and posts its own notifications, so the foreground
      // presentation options only apply here.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: false,
        sound: true,
      );
    } else {
      _listenForAndroidNotificationTaps();
    }

    // A rotated token can no longer be delivered to, so every server the app is
    // registered with needs the new one.
    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      if (!mounted) return;

      context.read<PushSubBloc>().add(PushSubCheck());
      context.read<PushHealthBloc>().add(PushHealthCheck());

      await pushRegistrationChange();
    });
  }

  /// Android posts notifications natively, so a tap arrives over a platform
  /// channel rather than through the messaging plugin.
  void _listenForAndroidNotificationTaps() {
    const channel = MethodChannel('com.tautulli.tautulli_remote/notification_tap');

    channel.setMethodCallHandler((call) async {
      if (call.method == 'onNotificationTapped') {
        final arguments = Map<String, dynamic>.from(call.arguments as Map);
        await _handleNotificationAction(arguments['action'] as String?);
      }
    });

    // Collect the tap that launched the app, if there was one. Guarded because
    // an unanswered channel throws, and an unhandled error here would be
    // reported as a fatal crash on every single launch.
    channel
        .invokeMapMethod<String, dynamic>('getLaunchNotification')
        .then((launch) async {
          if (launch != null) {
            await _handleNotificationAction(launch['action'] as String?);
          }
        })
        .catchError((Object e) {
          di.sl<Logging>().warning('Notifications :: Unable to read the launching notification [$e]');
        });
  }

  Future<void> _handleRemoteMessage(RemoteMessage message) async {
    final payload = NotificationHelper.unwrapPayload(message.data);

    // The iOS extension decrypts on arrival and caches the action, which spares
    // repeating the key derivation here just to decide where to navigate.
    String? action = await NotificationHelper.readCachedAction(payload?['server_id'], message.messageId);

    action ??= (await NotificationHelper.extractAdditionalData(payload))?['action'];

    await _handleNotificationAction(action);
  }

  Future<void> _handleNotificationAction(String? action) async {
    if (action == null || action.isEmpty) return;

    await navigatorReady();

    final isCupertino = currentAppStyle == AppStyle.cupertino;

    if (isCupertino) {
      switch (action) {
        case ('watched'):
          historyRefreshNotifier.value = true;
          cupertinoTabController.index = 1;
          return;
        case ('created'):
          recentlyAddedRefreshNotifier.value = true;
          cupertinoTabController.index = 2;
          return;
        default:
          cupertinoTabController.index = 0;
      }
    } else {
      switch (action) {
        case ('watched'):
          navigatorKey.currentState?.pushReplacementNamed(
            MaterialStyleHistoryPage.routeName,
            arguments: {'refreshOnLoad': true},
          );
          return;
        case ('created'):
          navigatorKey.currentState?.pushReplacementNamed(
            MaterialStyleRecentlyAddedPage.routeName,
            arguments: {'refreshOnLoad': true},
          );
          return;
        default:
          navigatorKey.currentState?.pushReplacementNamed('/activity');
      }
    }
  }

  /// Re-registers when a server was last sent a different push token from the
  /// one a registration would send now.
  ///
  /// Runs at launch and on every resume, which covers a token refreshed while
  /// the app was not running and the notification permission being switched in
  /// the OS settings, in either direction. The token itself does not change with
  /// the permission, so [pushDisabled] is compared like any other token.
  Future<void> checkIfPushTokenChanged() async {
    //! Wait for SettingsBloc to be SettingsSuccess
    // Checked before subscribing: this runs after several awaits, so the state
    // has usually already arrived, and firstWhere on a stream that has already
    // emitted would wait for a second event that never comes.
    final settingsBloc = context.read<SettingsBloc>();
    if (settingsBloc.state is! SettingsSuccess) {
      await settingsBloc.stream.firstWhere((state) => state is SettingsSuccess);
    }

    final token = await _registrationToken();
    if (token == null) return;

    final servers = await di.sl<Settings>().getAllServers();
    if (servers.every((server) => di.sl<Settings>().getLastRegisteredPushToken(server.tautulliId) == token)) return;

    di.sl<Logging>().info(
      'Notifications :: A server has not been sent the current push token, updating server registration',
    );

    await pushRegistrationChange();
  }

  /// The push token a registration would send now, or null while it cannot be
  /// determined. That is transient, and registering through it would fail on
  /// every server anyway.
  Future<String?> _registrationToken() async {
    try {
      return await di.sl<Push>().tokenForRegistration;
    } catch (_) {
      return null;
    }
  }

  void initializeFLogConfiguration() {
    FLog.applyConfigurations(
      LogsConfig()..activeLogLevel = LogLevel.ALL,
    );
  }

  Future<void> checkForAppUpdate() async {
    //! Wait for SettingsBloc to be SettingsSuccess
    await context.read<SettingsBloc>().stream.firstWhere((state) => state is SettingsSuccess);

    try {
      final String storeVersion;
      if (Platform.isIOS) {
        storeVersion = (await AppVersionUpdate.checkForUpdates(appleId: '1570909086')).storeVersion ?? '';
      } else {
        final info = await InAppUpdate.checkForUpdate();
        // Play gives an arbitrary version code when there is no update.
        storeVersion = info.updateAvailability == UpdateAvailability.updateAvailable
            ? '${info.availableVersionCode ?? ''}'
            : '';
      }

      final packageInfo = di.sl<PackageInformation>();
      di.sl<Logging>().info(
        'App Update :: Installed: ${await packageInfo.version} (${await packageInfo.buildNumber}) | Store: ${storeVersion.isEmpty ? 'no update' : storeVersion}',
      );

      if (!mounted) return;
      context.read<SettingsBloc>().add(SettingsUpdateStoreVersion(storeVersion: storeVersion));
    } catch (e) {
      di.sl<Logging>().warning('App Update :: Failed to check for updates [$e]');
    }
  }

  /// Whether the server that answered [registerDevice] can be recorded as push
  /// registered.
  ///
  /// A server too old to store the push token accepts the registration but has
  /// nowhere to put it, so it must not be recorded as registered. Shared by
  /// every path that re-registers, so they cannot disagree about the answer.
  bool _pushRegistered(
    String token,
    dartz.Tuple2<RegisterDeviceModel, bool>? registerDevice,
  ) {
    return token != pushDisabled && MinimumVersion.supportsPush(registerDevice?.value1.tautulliVersion);
  }

  /// Records what a successful registration just established about [server].
  ///
  /// The flag and the server version are written together so that a server one
  /// launch-time check has already registered is not registered again by
  /// another: each registration costs a relay lookup on the Tautulli side.
  ///
  /// Only the flag is written to the server's row. [server] was read before the
  /// registrations this pass waited on, and writing all of it back would revert
  /// anything changed meanwhile: an edited address or header, a failover, a
  /// re-registration.
  ///
  /// The flag follows the token registerDevice recorded as sent to [server], not
  /// one read before the pass's network calls: the two can differ, and nothing
  /// registers the server again to correct the flag.
  Future<void> _recordRegistration(
    ServerModel server,
    dartz.Tuple2<RegisterDeviceModel, bool>? registerDevice,
  ) async {
    final sentToken = di.sl<Settings>().getLastRegisteredPushToken(server.tautulliId) ?? '';
    await di.sl<Settings>().updatePushRegistered(
      tautulliId: server.tautulliId,
      pushRegistered: sentToken.isNotEmpty && _pushRegistered(sentToken, registerDevice),
    );

    final version = registerDevice?.value1.tautulliVersion;
    if (version != null) {
      await di.sl<Settings>().setLastRegisteredServerVersion(server.tautulliId, version);
    }
  }

  /// Runs the launch-time registration checks in order.
  ///
  /// Sequential rather than concurrent: the app-version pass records the server
  /// version it registered against, and that is what stops the version pass
  /// registering the same server a second time on the one launch where both
  /// triggers are true — an app update that has never recorded a version.
  Future<void> checkLaunchRegistration() async {
    await checkIfRegistrationUpdateNeeded();
    await checkIfServerVersionChanged();
    await checkIfPushTokenChanged();
  }

  /// Re-registers a server whose Tautulli version has changed since this device
  /// last registered with it.
  ///
  /// Nothing else notices a server-side change. A Tautulli too old to store the
  /// push token accepts the registration and drops it, so after the user updates
  /// that server it holds no token and cannot notify this device — silently, and
  /// for as long as the user does not re-register by hand. Registering again is
  /// the only way to hand over the token, so the version is what decides when to
  /// do it: reading it is a cheap call to the user's own Tautulli, while
  /// registering costs a relay lookup on the server side.
  ///
  /// A version that has never been recorded also re-registers, so a device that
  /// updated to this build gets one pass to repair a server it already lost.
  Future<void> checkIfServerVersionChanged() async {
    //! Wait for SettingsBloc to be SettingsSuccess
    final settingsBloc = context.read<SettingsBloc>();
    if (settingsBloc.state is! SettingsSuccess) {
      await settingsBloc.stream.firstWhere((state) => state is SettingsSuccess);
    }

    final servers = await di.sl<Settings>().getAllServers();
    if (servers.isEmpty) return;

    for (ServerModel server in servers) {
      final failureOrVersion = await di.sl<Settings>().getTautulliVersion(server.tautulliId);

      final currentVersion = failureOrVersion.toOption().toNullable()?.value1;
      // Unreachable or too old to answer. Leave the recorded version alone so
      // the comparison is retried on the next launch rather than being resolved
      // against a version that was never read.
      if (currentVersion == null) continue;

      final lastVersion = di.sl<Settings>().getLastRegisteredServerVersion(server.tautulliId);
      if (lastVersion == currentVersion) continue;

      di.sl<Logging>().info(
        'Notifications :: ${server.plexName} reports $currentVersion, last registered against ${lastVersion ?? 'nothing'}, updating registration',
      );

      final failureOrRegisterDevice = await updateServerRegistration(server);

      if (failureOrRegisterDevice.isLeft()) {
        di.sl<Logging>().error(
          'Notifications :: Failed to update registration for ${server.plexName} after a server version change',
        );
        // Deliberately not recorded, so the next launch tries again.
        continue;
      }

      await _recordRegistration(
        server,
        failureOrRegisterDevice.toOption().toNullable(),
      );

      di.sl<Logging>().info(
        'Notifications :: Updated registration for ${server.plexName} after a server version change',
      );
    }
  }

  Future<void> checkIfRegistrationUpdateNeeded() async {
    //! Wait for SettingsBloc to be SettingsSuccess
    // Checked before subscribing: firstWhere on a stream that has already
    // emitted waits for a second event that never comes, which would hang this
    // method and, because the launch checks run in order, the version check
    // behind it.
    final settingsBloc = context.read<SettingsBloc>();
    if (settingsBloc.state is! SettingsSuccess) {
      await settingsBloc.stream.firstWhere((state) => state is SettingsSuccess);
    }

    if (di.sl<Settings>().getRegistrationUpdateNeeded()) {
      final servers = await di.sl<Settings>().getAllServers();

      if (servers.isNotEmpty) {
        di.sl<Logging>().info(
          'Settings :: App version changed, updating server registration',
        );

        for (ServerModel server in servers) {
          final failureOrRegisterDevice = await updateServerRegistration(server);

          // Either.fold does not await async callbacks — use if/else so the
          // await on _recordRegistration is properly sequenced before setRegistrationUpdateNeeded.
          if (failureOrRegisterDevice.isLeft()) {
            di.sl<Logging>().error(
              'Settings :: Failed to update registration for ${server.plexName} with new app version',
            );
          } else {
            // The registration just told us what this server supports, so record it.
            await _recordRegistration(
              server,
              failureOrRegisterDevice.toOption().toNullable(),
            );

            di.sl<Logging>().info(
              'Settings :: Updated registration for ${server.plexName} with new app version',
            );

            di.sl<Settings>().setRegistrationUpdateNeeded(false);
          }
        }
      }
    }
  }

  // On iOS a grant mints a token, so onTokenRefresh and the consent listener
  // both land here; they want the same token, so the second waits on the first.
  Future<void> pushRegistrationChange() =>
      _registrationInFlight ??= _pushRegistrationChange().whenComplete(() => _registrationInFlight = null);

  Future<void> _pushRegistrationChange() async {
    di.sl<Logging>().info(
      'Notifications :: Push registration changed, updating server registration in 5 seconds',
    );

    await Future.delayed(const Duration(seconds: 5));

    // Read after the wait, so a server added meanwhile without a token gets it.
    final servers = await di.sl<Settings>().getAllServers();
    final token = await _registrationToken();
    if (token == null) {
      di.sl<Logging>().warning('Notifications :: Unable to determine the push token, server registration not updated');
      return;
    }

    for (ServerModel server in servers) {
      // Each registration costs the server a relay lookup, so a server already
      // sent this token is left alone, and one that keeps failing is retried on
      // its own. Skipped servers miss the new app version, so the app-update
      // flag is left for checkIfRegistrationUpdateNeeded to clear.
      if (di.sl<Settings>().getLastRegisteredPushToken(server.tautulliId) == token) continue;

      final failureOrRegisterDevice = await updateServerRegistration(server);

      // Either.fold does not await async callbacks — use if/else so the
      // await on _recordRegistration is properly sequenced.
      if (failureOrRegisterDevice.isLeft()) {
        di.sl<Logging>().error(
          'Notifications :: Failed to update registration for ${server.plexName} with push token',
        );
      } else {
        await _recordRegistration(
          server,
          failureOrRegisterDevice.toOption().toNullable(),
        );

        di.sl<Logging>().info(
          'Notifications :: Updated registration for ${server.plexName} with push token',
        );
      }
    }

    // A permission switched while this pass ran was handed this pass by the
    // single flight instead of starting its own, so look once more.
    final latest = await _registrationToken();
    if (latest != null && latest != token) await _pushRegistrationChange();
  }

  Future<dartz.Either<Failure, dartz.Tuple2<RegisterDeviceModel, bool>>> updateServerRegistration(
    ServerModel server,
  ) async {
    final bool usePrimary = server.primaryActive ?? true;
    final bool secondaryAvailable =
        server.secondaryConnectionProtocol != null && server.secondaryConnectionDomain != null;

    if (!usePrimary && !secondaryAvailable) {
      di.sl<Logging>().warning(
        'TautulliRemote :: Secondary connection details missing for ${server.plexName} — falling back to primary for registration update',
      );
    }

    final bool useSecondary = !usePrimary && secondaryAvailable;

    String connectionProtocol = useSecondary ? server.secondaryConnectionProtocol! : server.primaryConnectionProtocol;
    String connectionDomain = useSecondary ? server.secondaryConnectionDomain! : server.primaryConnectionDomain;
    String? connectionPath = useSecondary ? server.secondaryConnectionPath : server.primaryConnectionPath;

    final failureOrRegisterDevice = await di.sl<Settings>().registerDevice(
      connectionProtocol: connectionProtocol,
      connectionDomain: connectionDomain,
      connectionPath: connectionPath ?? '',
      deviceToken: server.deviceToken,
      customHeaders: server.customHeaders,
      tautulliId: server.tautulliId,
    );

    return failureOrRegisterDevice;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PushPrivacyBloc, PushPrivacyState>(
      // Only a grant or revoke passes through InProgress; the launch check does not.
      listenWhen: (previous, current) => previous is PushPrivacyInProgress && current.isSettled,
      listener: (context, state) {
        // Consent is what allows a token to be minted, so the subscription state
        // is stale until consent settles. Re-read it here rather than at each
        // call site, so nothing has to hold a BuildContext across the grant.
        context.read<PushSubBloc>().add(PushSubCheck());
        pushRegistrationChange();
      },
      child: const AppFramework(),
    );
  }
}
