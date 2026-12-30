import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:f_logs/f_logs.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tautulli_remote/core/device_info/device_info.dart';
import 'package:tautulli_remote/core/package_information/package_information.dart';
import 'package:tautulli_remote/core/widgets/base/sensitive_text.dart';
import 'package:tautulli_remote/core/widgets/cupertino/cupertino_style_settings_not_loaded.dart';
import 'package:tautulli_remote/core/widgets/material/material_style_settings_not_loaded.dart';
import 'package:tautulli_remote/dependency_injection.dart' as di;
import 'package:tautulli_remote/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/logging/presentation/bloc/logging_bloc.dart';
import 'package:tautulli_remote/features/logging/presentation/bloc/logging_export_bloc.dart';
import 'package:tautulli_remote/features/logging/presentation/pages/cupertino/cupertino_style_logs_page.dart';
import 'package:tautulli_remote/features/logging/presentation/pages/material/material_style_logs_page.dart';
import 'package:tautulli_remote/features/push/domain/entities/push_status.dart';
import 'package:tautulli_remote/features/push/domain/usecases/push.dart';
import 'package:tautulli_remote/features/push/presentation/bloc/push_health_bloc.dart';
import 'package:tautulli_remote/features/push/presentation/bloc/push_status_bloc.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tautulli_remote/features/settings/presentation/pages/cupertino/cupertino_style_data_dump_page.dart';
import 'package:tautulli_remote/features/settings/presentation/pages/material/material_style_data_dump_page.dart';
import 'package:tautulli_remote/translations/locale_keys.g.dart';
import 'package:version/version.dart';

class _SettingsBloc extends Fake implements SettingsBloc {
  final events = <SettingsEvent>[];

  @override
  SettingsState get state => SettingsFailure();

  @override
  Stream<SettingsState> get stream => const Stream.empty();

  @override
  void add(SettingsEvent event) => events.add(event);
}

class _AnnouncementsBloc extends Fake implements AnnouncementsBloc {
  @override
  AnnouncementsState get state => AnnouncementsInitial();

  @override
  Stream<AnnouncementsState> get stream => const Stream.empty();
}

class _DeviceInfo extends Fake implements DeviceInfo {
  @override
  Future<String?> get model async => 'Phone';

  @override
  String get platform => 'android';

  @override
  Future<String?> get uniqueId async => 'unique-id';

  @override
  Future<Version> get version async => Version(16, 0, 0);
}

class _PackageInformation extends Fake implements PackageInformation {
  @override
  Future<String> get buildNumber async => '45';

  @override
  Future<String> get version async => '1.2.3';
}

class _Logging extends Fake implements Logging {
  @override
  Future<List<Log>> getAllLogs() async => [];

  @override
  void error(String text) {}

  @override
  void info(String text) {}
}

class _Push extends Fake implements Push {
  @override
  Future<PushHealth> get isReachable async => PushHealth.offline;
}

/// The app's own Navigator is missing while settings have not loaded, so neither page can rely on it or on the settings.
void main() {
  setUpAll(() {
    EasyLocalization.logger.enableBuildModes = [];
    di.sl.registerSingleton<DeviceInfo>(_DeviceInfo());
    di.sl.registerSingleton<PackageInformation>(_PackageInformation());
    di.sl.registerFactory(() => LoggingBloc(logging: _Logging()));
    di.sl.registerFactory(() => LoggingExportBloc(logging: _Logging()));
    di.sl.registerFactory(() => PushStatusBloc(logging: _Logging(), push: _Push()));
  });

  tearDownAll(di.sl.reset);

  Future<void> check(WidgetTester tester, {required Widget app, required Type logs, required Type dataDump}) async {
    final settingsBloc = _SettingsBloc();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SettingsBloc>.value(value: settingsBloc),
          BlocProvider<AnnouncementsBloc>.value(value: _AnnouncementsBloc()),
          BlocProvider(
            create: (_) => PushHealthBloc(logging: _Logging(), push: _Push()),
          ),
        ],
        child: app,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(LocaleKeys.settings_load_failed_message), findsOne);

    // Text this large fills the screen, and the message still has to clear the status bar.
    tester.view.padding = FakeViewPadding(top: 60 * tester.view.devicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 6;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text(LocaleKeys.settings_load_failed_message)).dy, greaterThanOrEqualTo(60));
    tester.view.resetPadding();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    await tester.pumpAndSettle();

    await tester.tap(find.text(LocaleKeys.logs_title));
    await tester.pumpAndSettle();
    expect(find.byType(logs), findsOne);

    await tester.tap(find.text(LocaleKeys.app_logs_title));
    await tester.pumpAndSettle();
    expect(find.text(LocaleKeys.logs_empty_message), findsOne);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(logs), findsOne);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(logs), findsNothing);

    await tester.tap(find.text(LocaleKeys.data_dump_title));
    await tester.pumpAndSettle();
    expect(find.byType(dataDump), findsOne);
    expect(find.text('1.2.3'), findsOne);
    expect(find.text('App Settings'), findsOne);
    expect(find.text('unique-id'), findsNothing);
    expect(find.text(redactedString), findsOne);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(dataDump), findsNothing);

    // Nothing left to go back to, so the system closes the app.
    expect(await tester.binding.handlePopRoute(), isFalse);
    expect(settingsBloc.events, isEmpty);
  }

  testWidgets('Material settings error opens the logs and the data dump', (tester) async {
    await check(
      tester,
      app: MaterialApp(home: const SizedBox(), builder: (_, _) => const MaterialStyleSettingsNotLoaded()),
      logs: MaterialStyleLogsPage,
      dataDump: MaterialStyleDataDumpPage,
    );
  });

  testWidgets('Cupertino settings error opens the logs and the data dump', (tester) async {
    await check(
      tester,
      app: CupertinoApp(home: const SizedBox(), builder: (_, _) => const CupertinoStyleSettingsNotLoaded()),
      logs: CupertinoStyleLogsPage,
      dataDump: CupertinoStyleDataDumpPage,
    );
  });
}
