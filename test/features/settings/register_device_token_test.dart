import 'package:dartz/dartz.dart' show Left;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tautulli/tautulli.dart' as pkg;
import 'package:tautulli_remote/core/api/api_result.dart';
import 'package:tautulli_remote/core/api/tautulli_connection_adapter.dart';
import 'package:tautulli_remote/core/database/data/datasources/database.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/device_info/device_info.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/local_storage/local_storage.dart';
import 'package:tautulli_remote/core/network_info/network_info.dart';
import 'package:tautulli_remote/core/package_information/package_information.dart';
import 'package:tautulli_remote/dependency_injection.dart' as di;
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/push/data/datasources/push_data_source.dart';
import 'package:tautulli_remote/features/push/domain/entities/push_status.dart';
import 'package:tautulli_remote/features/settings/data/datasources/settings_data_source.dart';
import 'package:tautulli_remote/features/settings/data/models/custom_header_model.dart';
import 'package:tautulli_remote/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/register_device_bloc.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';

class _Messaging extends Fake implements FirebaseMessaging {
  /// Null while Google can't be reached.
  String? googleToken;
  bool allowed = true;

  @override
  Future<String?> getToken({String? vapidKey, dynamic serviceWorkerScriptPath}) async =>
      googleToken ?? (throw Exception('SERVICE_NOT_AVAILABLE'));

  @override
  Future<NotificationSettings> getNotificationSettings() async => NotificationSettings(
    authorizationStatus: allowed ? AuthorizationStatus.authorized : AuthorizationStatus.denied,
    alert: AppleNotificationSetting.enabled,
    announcement: AppleNotificationSetting.enabled,
    badge: AppleNotificationSetting.enabled,
    carPlay: AppleNotificationSetting.enabled,
    criticalAlert: AppleNotificationSetting.enabled,
    lockScreen: AppleNotificationSetting.enabled,
    notificationCenter: AppleNotificationSetting.enabled,
    providesAppNotificationSettings: AppleNotificationSetting.enabled,
    showPreviews: AppleShowPreviewSetting.always,
    sound: AppleNotificationSetting.enabled,
    timeSensitive: AppleNotificationSetting.enabled,
  );
}

/// A Tautulli server that keeps the push tokens it is sent.
class _Tautulli extends Fake implements TautulliConnectionAdapter, pkg.TautulliClient {
  final tokens = <String>[];
  String version = 'v2.18.0';

  @override
  Future<ApiResult<T>> callDirect<T>({
    required String protocol,
    required String domain,
    String? path,
    required String apiKey,
    Map<String, String> extraHeaders = const {},
    List<CustomHeaderModel>? customHeaders,
    bool trustCert = false,
    required Future<T> Function(pkg.TautulliClient client) action,
  }) async => ApiResult(data: await action(this), primaryActive: true);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName != #execute) return super.noSuchMethod(invocation);
    tokens.add((invocation.namedArguments[#params] as Map)['push_token'] as String);
    return Future<Map<String, dynamic>>.value({
      'data': {
        'server_id': 'new',
        'pms_name': 'Plex',
        'pms_identifier': 'plex',
        'pms_plexpass': 1,
        'tautulli_version': version,
      },
    });
  }
}

class _DBProvider extends Fake implements DBProvider {
  List<ServerModel> servers = [];

  @override
  Future<List<ServerModel>> getAllServers() async => servers;

  @override
  Future<ServerModel?> getServerByTautulliId(String tautulliId) async =>
      servers.where((server) => server.tautulliId == tautulliId).firstOrNull;
}

class _DeviceInfo extends Fake implements DeviceInfo {
  @override
  Future<String?> get model async => 'Phone';

  @override
  String get platform => 'android';

  @override
  Future<String?> get uniqueId async => 'device';
}

class _NetworkInfo extends Fake implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
}

class _PackageInformation extends Fake implements PackageInformation {
  @override
  Future<String> get version async => '3.6.4';
}

class _Logging extends Fake implements Logging {
  @override
  void error(String text, {StackTrace? stackTrace}) {}
}

class _SettingsBloc extends Fake implements SettingsBloc {
  final events = <SettingsEvent>[];

  @override
  void add(SettingsEvent event) => events.add(event);
}

ServerModel _server(String id) => ServerModel(
  id: 1,
  sortIndex: 0,
  plexName: id,
  plexIdentifier: 'plex',
  tautulliId: id,
  primaryConnectionAddress: 'http://test',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: 'test',
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: const [],
);

void main() {
  late _Messaging messaging;
  late _Tautulli tautulli;
  late _DBProvider db;
  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    messaging = _Messaging();
    tautulli = _Tautulli();
    db = _DBProvider();
    settings = Settings(
      repository: SettingsRepositoryImpl(
        dataSource: SettingsDataSourceImpl(
          dbProvider: db,
          deviceInfo: _DeviceInfo(),
          localStorage: LocalStorageImpl(await SharedPreferences.getInstance()),
          packageInfo: _PackageInformation(),
          adapterProvider: () => tautulli,
        ),
        networkInfo: _NetworkInfo(),
      ),
    );
    await settings.setNotificationsConsented(true);
    di.sl.registerSingleton<PushDataSource>(
      PushDataSourceImpl(
        client: MockClient((_) async => http.Response('', 200)),
        messaging: messaging,
        networkInfo: _NetworkInfo(),
        settings: settings,
        logging: _Logging(),
      ),
    );
  });

  tearDown(() => di.sl.reset());

  Future<void> sentBefore(Map<String, String> tokens) async {
    final storage = await SharedPreferences.getInstance();
    for (final MapEntry(key: id, value: token) in tokens.entries) {
      await storage.setString('$lastRegisteredPushTokenPrefix$id', token);
    }
  }

  /// Registers the server 'new' from the registration page.
  Future<({String token, bool pushRegistered, bool isUpdate})> register() async {
    final settingsBloc = _SettingsBloc();
    final bloc = RegisterDeviceBloc(logging: _Logging(), settings: settings, settingsBloc: settingsBloc);
    bloc.add(
      const RegisterDeviceStarted(
        primaryConnectionAddress: 'http://test',
        secondaryConnectionAddress: '',
        deviceToken: 'token',
        headers: [],
      ),
    );
    final result = await bloc.stream.firstWhere((state) => state is! RegisterDeviceInProgress);
    await bloc.close();
    return (
      token: tautulli.tokens.single,
      pushRegistered: switch (settingsBloc.events.single) {
        SettingsAddServer(:final pushRegistered) || SettingsUpdateServer(:final pushRegistered) => pushRegistered,
        _ => throw StateError('No server was saved'),
      },
      isUpdate: (result as RegisterDeviceSuccess).isUpdate,
    );
  }

  test('a server is sent the current token', () async {
    messaging.googleToken = 'current';
    db.servers = [_server('other')];
    await sentBefore({'other': 'old'});

    expect(await register(), (token: 'current', pushRegistered: true, isUpdate: false));
    expect(settings.getLastRegisteredPushToken('new'), 'current');
  });

  test('a Tautulli too old for push tokens is not marked as registered', () async {
    messaging.googleToken = 'current';
    tautulli.version = 'v2.17.2';

    expect(await register(), (token: 'current', pushRegistered: false, isUpdate: false));
  });

  test('a server can be added without a token', () async {
    expect(await register(), (token: pushDisabled, pushRegistered: false, isUpdate: false));
    // What makes the launch and resume checks send the token once there is one.
    expect(settings.getLastRegisteredPushToken('new'), pushDisabled);
  });

  test('a server added without a current token is sent the one another server has', () async {
    db.servers = [_server('disabled'), _server('cleared'), _server('never'), _server('other')];
    await sentBefore({'disabled': pushDisabled, 'cleared': '', 'other': 'working'});

    expect(await register(), (token: 'working', pushRegistered: true, isUpdate: false));
  });

  test('registering a server again keeps its token', () async {
    db.servers = [_server('new')];
    await sentBefore({'new': 'working'});

    expect(await register(), (token: 'working', pushRegistered: true, isUpdate: true));
  });

  test('a token sent to a server that is no longer in the app is not used', () async {
    await sentBefore({'removed': 'old'});

    expect((await register()).token, pushDisabled);
  });

  for (final (reason, turnOff) in [
    ('turned off in the app', () => settings.setNotificationsConsented(false)),
    ('blocked on the phone', () async => messaging.allowed = false),
  ]) {
    test('no token is sent while notifications are $reason', () async {
      messaging.googleToken = 'current';
      db.servers = [_server('new')];
      await sentBefore({'new': 'working'});
      await turnOff();

      expect(await register(), (token: pushDisabled, pushRegistered: false, isUpdate: true));
    });
  }

  test('an automatic registration waits for the token', () async {
    db.servers = [_server('new')];
    await sentBefore({'new': 'working'});

    final result = await settings.registerDevice(
      connectionProtocol: 'http',
      connectionDomain: 'test',
      connectionPath: '',
      deviceToken: 'token',
      tautulliId: 'new',
    );

    expect(result, Left<Failure, dynamic>(PushTokenUnavailableFailure()));
    expect(tautulli.tokens, isEmpty);
    expect(settings.getLastRegisteredPushToken('new'), 'working');
  });
}
