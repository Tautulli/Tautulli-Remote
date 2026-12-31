import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_crashlytics_platform_interface/firebase_crashlytics_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tautulli_remote/core/database/data/datasources/database.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/device_info/device_info.dart';
import 'package:tautulli_remote/core/local_storage/local_storage.dart';
import 'package:tautulli_remote/core/manage_cache/manage_cache.dart';
import 'package:tautulli_remote/core/network_info/network_info.dart';
import 'package:tautulli_remote/core/package_information/package_information.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/data/datasources/settings_data_source.dart';
import 'package:tautulli_remote/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';

const _server = ServerModel(
  id: 1,
  sortIndex: 0,
  plexName: 'Test',
  plexIdentifier: 'plex',
  tautulliId: 'tautulli',
  primaryConnectionAddress: 'http://test',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: 'test',
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: [],
);

const _otherServer = ServerModel(
  id: 2,
  sortIndex: 1,
  plexName: 'Other',
  plexIdentifier: 'plex2',
  tautulliId: 'other',
  primaryConnectionAddress: 'http://other',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: 'other',
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: [],
);

class _DBProvider extends Fake implements DBProvider {
  List<ServerModel>? servers = [];

  @override
  Future<List<ServerModel>> getAllServers() async =>
      servers ?? (throw Exception('database unavailable at http://test/path'));
}

class _DeviceInfo extends Fake implements DeviceInfo {
  _DeviceInfo(this.platform);

  @override
  final String platform;
}

class _Logging extends Fake implements Logging {
  @override
  void debug(String text) {}

  @override
  void info(String text) {}

  @override
  void warning(String text) {}
}

class _ManageCache extends Fake implements ManageCache {}

class _NetworkInfo extends Fake implements NetworkInfo {}

class _PackageInformation extends Fake implements PackageInformation {
  @override
  Future<String> get buildNumber async => '201';

  @override
  Future<String> get version async => '3.6.4';
}

class _FirebaseApp extends MockFirebaseApp {
  @override
  Future<List<CoreInitializeResponse>> initializeCore() async => [
    for (final app in await super.initializeCore())
      CoreInitializeResponse(
        name: app.name,
        options: app.options,
        pluginConstants: {
          'plugins.flutter.io/firebase_crashlytics': {'isCrashlyticsCollectionEnabled': true},
        },
      ),
  ];
}

class _Crashlytics extends FirebaseCrashlyticsPlatform {
  _Crashlytics() : super(appInstance: Firebase.app());

  final reports = <String>[];

  @override
  FirebaseCrashlyticsPlatform setInitialValues({required bool isCrashlyticsCollectionEnabled}) => this;

  @override
  Future<void> recordError({
    required String exception,
    required String information,
    required String? reason,
    bool fatal = false,
    String? buildId,
    List<String> loadingUnits = const [],
    List<Map<String, String>>? stackTraceElements,
  }) async => reports.add('${fatal ? 'fatal' : 'non-fatal'}: $exception');
}

Future<SettingsBloc> _bloc(DBProvider db, {String platform = 'android'}) async => SettingsBloc(
  logging: _Logging(),
  manageCache: _ManageCache(),
  settings: Settings(
    repository: SettingsRepositoryImpl(
      dataSource: SettingsDataSourceImpl(
        dbProvider: db,
        deviceInfo: _DeviceInfo(platform),
        localStorage: LocalStorageImpl(await SharedPreferences.getInstance()),
        packageInfo: _PackageInformation(),
        adapterProvider: () => throw UnimplementedError(),
      ),
      networkInfo: _NetworkInfo(),
    ),
  ),
);

void main() {
  late _Crashlytics crashlytics;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestFirebaseCoreHostApi.setUp(_FirebaseApp());
    await Firebase.initializeApp();
    FirebaseCrashlyticsPlatform.instance = crashlytics = _Crashlytics();
  });

  setUp(() => crashlytics.reports.clear());

  // Anything but SettingsSuccess makes both app builders remove the Navigator, which sends the user back to the
  // home page.
  test('reloading loaded settings never leaves SettingsSuccess', () async {
    SharedPreferences.setMockInitialValues({});
    final db = _DBProvider();
    final bloc = await _bloc(db);
    final states = <SettingsState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const SettingsLoad(updateServerInfo: false));
    await bloc.stream.firstWhere((state) => state is SettingsSuccess);
    expect(states, [isA<SettingsInProgress>(), isA<SettingsSuccess>()]);

    states.clear();
    db.servers = [_server];
    bloc.add(const SettingsLoad(updateServerInfo: false));
    await bloc.stream.first;
    expect(states, [isA<SettingsSuccess>()]);
    expect((bloc.state as SettingsSuccess).serverList, [_server]);

    states.clear();
    final loaded = bloc.state;
    db.servers = null;
    bloc.add(const SettingsLoad(updateServerInfo: false));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(states, isEmpty);
    expect(bloc.state, loaded);
    expect(crashlytics.reports, isEmpty);

    await subscription.cancel();
    await bloc.close();
  });

  for (final (name, savedId, servers, activeServer, idAfter, reports) in [
    ('the saved server', 'other', [_server, _otherServer], _otherServer, 'other', []),
    (
      'the first server when the saved one is missing',
      'gone',
      [_server, _otherServer],
      _server,
      'tautulli',
      ['non-fatal: Saved active server not found (2 other servers loaded)'],
    ),
    ('the first server when none is saved', '', [_server, _otherServer], _server, 'tautulli', []),
    (
      'no server when the saved one is missing and there are no others',
      'gone',
      <ServerModel>[],
      blankServer,
      'gone',
      ['non-fatal: Saved active server not found (0 other servers loaded)'],
    ),
    ('no server when there are none', '', <ServerModel>[], blankServer, '', []),
  ]) {
    test('loading settings activates $name', () async {
      SharedPreferences.setMockInitialValues({'activeServerId': savedId});
      final bloc = await _bloc(_DBProvider()..servers = servers);

      bloc.add(const SettingsLoad(updateServerInfo: false));
      final state = await bloc.stream.firstWhere((state) => state is! SettingsInProgress);
      expect((state as SettingsSuccess).appSettings.activeServer, activeServer);
      expect(bloc.settings.getActiveServerId(), idAfter);

      bloc.add(const SettingsLoad(updateServerInfo: false));
      await pumpEventQueue();
      expect(crashlytics.reports, reports);

      await bloc.close();
    });
  }

  for (final (platform, storeVersion, available) in [
    ('android', '202', true),
    ('android', '201', false),
    ('android', '200', false),
    ('android', '', false),
    ('ios', '3.10.0', true),
    ('ios', '3.6.4', false),
    ('ios', '3.6.3', false),
    ('ios', 'unreadable', false),
  ]) {
    test("a stored $platform store version of '$storeVersion' shows an update: $available", () async {
      SharedPreferences.setMockInitialValues({'appUpdateAvailable': true, 'storeVersion': storeVersion});
      final bloc = await _bloc(_DBProvider(), platform: platform);

      bloc.add(const SettingsLoad(updateServerInfo: false));
      final state = await bloc.stream.firstWhere((state) => state is! SettingsInProgress);
      expect((state as SettingsSuccess).appSettings.appUpdateAvailable, available);

      await bloc.close();
    });
  }

  test('a store check shows and clears the update', () async {
    SharedPreferences.setMockInitialValues({});
    final bloc = await _bloc(_DBProvider());
    bloc.add(const SettingsLoad(updateServerInfo: false));
    await bloc.stream.firstWhere((state) => state is SettingsSuccess);

    for (final (storeVersion, available) in [('202', true), ('', false)]) {
      bloc.add(SettingsUpdateStoreVersion(storeVersion: storeVersion));
      final state = await bloc.stream.first;
      expect((state as SettingsSuccess).appSettings.appUpdateAvailable, available);
    }

    await bloc.close();
  });

  test('failing to load settings at launch shows the error and reports it without the server address', () async {
    SharedPreferences.setMockInitialValues({});
    final bloc = await _bloc(_DBProvider()..servers = null);

    bloc.add(const SettingsLoad(updateServerInfo: false));
    await bloc.stream.firstWhere((state) => state is SettingsFailure);
    await bloc.close();
    expect(crashlytics.reports, [
      'non-fatal: Exception: database unavailable at <host>/path (loading settings at launch)',
    ]);
  });
}
