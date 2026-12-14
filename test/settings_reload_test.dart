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

class _DBProvider extends Fake implements DBProvider {
  List<ServerModel>? servers = [];

  @override
  Future<List<ServerModel>> getAllServers() async => servers ?? (throw Exception('database unavailable'));
}

class _DeviceInfo extends Fake implements DeviceInfo {
  @override
  String get platform => 'android';
}

class _Logging extends Fake implements Logging {
  @override
  void debug(String text) {}

  @override
  void info(String text) {}
}

class _ManageCache extends Fake implements ManageCache {}

class _NetworkInfo extends Fake implements NetworkInfo {}

class _PackageInformation extends Fake implements PackageInformation {}

/// Anything but [SettingsSuccess] makes both app builders remove the Navigator, which sends the user back to the
/// home page.
void main() {
  test('reloading loaded settings never leaves SettingsSuccess', () async {
    SharedPreferences.setMockInitialValues({});
    final db = _DBProvider();
    final bloc = SettingsBloc(
      logging: _Logging(),
      manageCache: _ManageCache(),
      settings: Settings(
        repository: SettingsRepositoryImpl(
          dataSource: SettingsDataSourceImpl(
            dbProvider: db,
            deviceInfo: _DeviceInfo(),
            localStorage: LocalStorageImpl(await SharedPreferences.getInstance()),
            packageInfo: _PackageInformation(),
            adapterProvider: () => throw UnimplementedError(),
          ),
          networkInfo: _NetworkInfo(),
        ),
      ),
    );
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

    await subscription.cancel();
    await bloc.close();
  });
}
