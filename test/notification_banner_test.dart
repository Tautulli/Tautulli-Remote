import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/types/app_style.dart';
import 'package:tautulli_remote/core/types/theme_type.dart';
import 'package:tautulli_remote/dependency_injection.dart' as di;
import 'package:tautulli_remote/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/push/domain/entities/push_status.dart';
import 'package:tautulli_remote/features/push/domain/usecases/push.dart';
import 'package:tautulli_remote/features/push/presentation/bloc/push_health_bloc.dart';
import 'package:tautulli_remote/features/push/presentation/bloc/push_privacy_bloc.dart';
import 'package:tautulli_remote/features/push/presentation/bloc/push_sub_bloc.dart';
import 'package:tautulli_remote/features/settings/data/models/app_settings_model.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tautulli_remote/features/settings/presentation/pages/cupertino/cupertino_style_settings_page.dart';
import 'package:tautulli_remote/features/settings/presentation/pages/material/material_style_settings_page.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/cupertino/cupertino_style_notifications_alert_card.dart';
import 'package:tautulli_remote/features/settings/presentation/widgets/material/material_style_settings_alert_banner.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

class _Logging extends Fake implements Logging {
  @override
  void debug(String text) {}

  @override
  void info(String text) {}

  @override
  void warning(String text) {}
}

class _SettingsBloc extends Fake implements SettingsBloc {
  @override
  final SettingsState state;

  _SettingsBloc([AppSettingsModel? appSettings])
    : state = appSettings == null ? SettingsInitial() : SettingsSuccess(serverList: const [], appSettings: appSettings);

  @override
  Stream<SettingsState> get stream => const Stream.empty();
}

class _AppSettings extends Fake implements AppSettingsModel {
  @override
  AppStyle get appStyle => AppStyle.material;

  @override
  bool get appUpdateAvailable => false;

  @override
  bool get doubleBackToExit => false;

  @override
  bool get maskSensitiveInfo => false;

  @override
  bool get multiserverActivity => false;

  @override
  bool get notificationsBannerDismissed => false;

  @override
  bool get notificationsConsented => true;

  @override
  int get refreshRate => 0;

  @override
  int get serverTimeout => 15;

  @override
  ThemeType get theme => ThemeType.tautulli;
}

class _Settings extends Fake implements Settings {
  @override
  String getHomePage() => 'activity';
}

class _AnnouncementsBloc extends Fake implements AnnouncementsBloc {
  @override
  AnnouncementsState get state => AnnouncementsInitial();

  @override
  Stream<AnnouncementsState> get stream => const Stream.empty();
}

class _Push extends Fake implements Push {
  bool consented = true;
  bool allowed = true;
  PushHealth health = PushHealth.reachable;
  Future<String> Function() readToken = () async => 'token';

  @override
  Future<bool> get hasConsented async => consented;

  @override
  Future<bool> get hasNotificationPermission async => allowed;

  @override
  Future<PushHealth> get isReachable async => health;

  @override
  Future<String> get token => readToken();
}

void main() {
  setUpAll(() {
    EasyLocalization.logger.enableBuildModes = [];
    di.sl.registerSingleton<Settings>(_Settings());
  });

  tearDownAll(di.sl.reset);

  final banners = <String, Widget Function()>{
    'Material': () => const MaterialApp(home: Scaffold(body: MaterialStyleSettingsAlertBanner())),
    'Cupertino': () => const CupertinoApp(home: CupertinoPageScaffold(child: CupertinoStyleNotificationsAlertCard())),
  };

  for (final MapEntry(key: style, value: banner) in banners.entries) {
    group(style, () {
      Future<PushSubBloc> open(WidgetTester tester, _Push push) async {
        final subBloc = PushSubBloc(logging: _Logging(), push: push);
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<SettingsBloc>.value(value: _SettingsBloc()),
              BlocProvider.value(value: subBloc),
              BlocProvider(
                create: (_) => PushHealthBloc(logging: _Logging(), push: push)..add(PushHealthCheck()),
              ),
              BlocProvider(
                create: (_) =>
                    PushPrivacyBloc(logging: _Logging(), push: push, settingsBloc: _SettingsBloc())
                      ..add(PushPrivacyCheck()),
              ),
            ],
            child: banner(),
          ),
        );
        subBloc.add(PushSubCheck());
        await tester.pump();
        await tester.pump();
        return subBloc;
      }

      testWidgets('notifications turned off on the phone lead to its settings, even if the relay is down', (
        tester,
      ) async {
        var opened = 0;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_permissions, (call) async {
          if (call.method == 'openAppSettings') opened++;
          return true;
        });
        addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_permissions, null));

        final push = _Push()
          ..allowed = false
          ..health = PushHealth.unreachable;
        final subBloc = await open(tester, push);

        expect(find.text(LocaleKeys.notification_permission_dialog_title), findsOne);
        expect(find.text(LocaleKeys.notification_permission_dialog_content), findsOne);
        expect(find.text(LocaleKeys.notifications_unreachable_title), findsNothing);

        await tester.tap(find.text(LocaleKeys.go_to_settings_title));
        expect(opened, 1);

        push.allowed = true;
        subBloc.add(PushSubCheck());
        await tester.pump();
        await tester.pump();

        expect(find.text(LocaleKeys.notification_permission_dialog_title), findsNothing);
        expect(find.text(LocaleKeys.notifications_unreachable_title), findsOne);
      });

      testWidgets('a token that is refused twice shows a warning', (tester) async {
        await open(tester, _Push()..readToken = () async => pushDisabled);

        await tester.pump(const Duration(seconds: 4));
        expect(find.text(LocaleKeys.notifications_error_registration_title), findsNothing);

        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(find.text(LocaleKeys.notifications_error_registration_title), findsOne);
        expect(find.text(LocaleKeys.notifications_error_registration_content), findsOne);
        expect(find.text(LocaleKeys.learn_more_title), findsOne);
      });

      testWidgets('a token that is only refused at first shows no warning', (tester) async {
        final push = _Push()..readToken = () async => pushDisabled;
        final subBloc = await open(tester, push);
        await tester.pump(const Duration(seconds: 4));

        push.readToken = () async => 'token';
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();

        expect(subBloc.state, PushSubSuccess());
        expect(find.text(LocaleKeys.notifications_error_registration_title), findsNothing);
      });

      testWidgets('a token lookup that timed out is not tried again', (tester) async {
        final push = _Push()..readToken = () => Future.delayed(const Duration(seconds: 10), () => pushDisabled);
        final subBloc = await open(tester, push);

        await tester.pump(const Duration(seconds: 10));
        expect(subBloc.state, PushSubTokenFailure());
      });

      testWidgets('the permission warning goes away while the token is still looked up', (tester) async {
        final push = _Push()..allowed = false;
        final subBloc = await open(tester, push);
        expect(find.text(LocaleKeys.notification_permission_dialog_title), findsOne);

        push
          ..allowed = true
          ..readToken = () => Completer<String>().future;
        subBloc.add(PushSubCheck());
        await tester.pump();
        await tester.pump();
        expect(find.text(LocaleKeys.notification_permission_dialog_title), findsNothing);
        await tester.pump(const Duration(seconds: 5));
      });

      testWidgets('Check Again checks the relay and the registration', (tester) async {
        final push = _Push()
          ..health = PushHealth.unreachable
          ..readToken = () => Future.delayed(const Duration(seconds: 10), () => pushDisabled);
        final subBloc = await open(tester, push);
        await tester.pump(const Duration(seconds: 10));
        expect(subBloc.state, PushSubTokenFailure());
        expect(find.text(LocaleKeys.notifications_unreachable_title), findsOne);
        expect(find.text(LocaleKeys.notifications_error_registration_title), findsNothing);

        push
          ..health = PushHealth.reachable
          ..readToken = () async => 'token';
        await tester.tap(find.text(LocaleKeys.check_again_title));
        await tester.pump();
        await tester.pump();
        expect(find.text(LocaleKeys.notifications_unreachable_title), findsNothing);
        expect(find.text(LocaleKeys.notifications_error_registration_title), findsNothing);
      });

      testWidgets('an older check that finishes last does not replace the newer answer', (tester) async {
        final slow = Completer<String>();
        final push = _Push()..readToken = () => slow.future;
        final subBloc = await open(tester, push);

        push.readToken = () async => 'token';
        subBloc.add(PushSubCheck());
        await tester.pump(const Duration(seconds: 6));
        slow.complete(pushDisabled);
        await tester.pump(const Duration(seconds: 10));
        await tester.pump();

        expect(subBloc.state, PushSubSuccess());
        expect(find.text(LocaleKeys.notifications_error_registration_title), findsNothing);
      });

      testWidgets('without consent only the consent warning shows', (tester) async {
        final push = _Push()..allowed = false;
        final subBloc = await open(tester, push);
        expect(subBloc.state, PushSubPermissionFailure());

        push.consented = false;
        subBloc.add(PushSubCheck());
        tester.element(find.byType(DefaultTextStyle).first).read<PushPrivacyBloc>().add(PushPrivacyCheck());
        await tester.pump();
        await tester.pump();
        expect(subBloc.state, PushSubInitial());
        expect(find.text(LocaleKeys.notifications_data_privacy_not_accepted_title), findsOne);
        expect(find.text(LocaleKeys.notification_permission_dialog_title), findsNothing);
      });
    });
  }

  final pages = <String, Widget Function()>{
    'Material': () => const MaterialApp(home: MaterialStyleSettingsView()),
    'Cupertino': () => const CupertinoApp(home: CupertinoStyleSettingsView(showBackButton: false)),
  };

  for (final MapEntry(key: style, value: page) in pages.entries) {
    testWidgets('$style: opening Settings checks the registration again', (tester) async {
      final push = _Push();
      final subBloc = PushSubBloc(logging: _Logging(), push: push);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsBloc>.value(value: _SettingsBloc(_AppSettings())),
            BlocProvider<AnnouncementsBloc>.value(value: _AnnouncementsBloc()),
            BlocProvider.value(value: subBloc),
            BlocProvider(
              create: (_) => PushHealthBloc(logging: _Logging(), push: push),
            ),
            BlocProvider(
              create: (_) => PushPrivacyBloc(logging: _Logging(), push: push, settingsBloc: _SettingsBloc()),
            ),
          ],
          child: page(),
        ),
      );
      await tester.pump();

      expect(subBloc.state, PushSubSuccess());
    });
  }
}
