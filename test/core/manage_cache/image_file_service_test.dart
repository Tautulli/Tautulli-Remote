import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/api/tautulli_connection_adapter.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/manage_cache/image_file_service.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/data/models/custom_header_model.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';

class _Settings extends Fake implements Settings {
  final List<ServerModel> servers;

  _Settings(this.servers);

  @override
  Future<List<ServerModel>> getAllServers() async => servers;

  @override
  Future<ServerModel?> getServerByTautulliId(String tautulliId) async =>
      servers.singleWhere((server) => server.tautulliId == tautulliId);
}

class _Logging extends Fake implements Logging {}

ServerModel _server(String id, String domain, List<CustomHeaderModel> customHeaders, {bool primaryActive = true}) =>
    ServerModel(
      sortIndex: 0,
      plexName: id,
      plexIdentifier: id,
      tautulliId: id,
      primaryConnectionAddress: 'http://$domain',
      primaryConnectionProtocol: 'http',
      primaryConnectionDomain: primaryActive ? domain : 'unreachable.test',
      secondaryConnectionAddress: 'http://$domain/tautulli',
      secondaryConnectionProtocol: 'http',
      secondaryConnectionDomain: domain,
      secondaryConnectionPath: '/tautulli',
      deviceToken: 'token+$id/=',
      primaryActive: primaryActive,
      pushRegistered: false,
      plexPass: false,
      customHeaders: customHeaders,
    );

const _headersOfA = {'Authorization': 'Basic A', 'X-Only-A': 'a'};

void main() {
  late HttpServer web;
  late String domain;
  late HttpHeaders received;

  setUp(() async {
    web = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    domain = '127.0.0.1:${web.port}';
    web.listen((request) {
      received = request.headers;
      request.response.close();
    });
  });

  tearDown(() => web.close(force: true));

  /// Loads a picture of the server called [id], with server A selected in the app.
  Future<void> load(String id, {bool primaryActive = true, Map<String, String> cacheHeaders = const {}}) async {
    final settings = _Settings([
      _server('A', domain, [
        for (final MapEntry(:key, :value) in _headersOfA.entries) CustomHeaderModel(key: key, value: value),
      ]),
      _server(
        'B',
        domain,
        const [CustomHeaderModel(key: 'Authorization', value: 'Basic B')],
        primaryActive: primaryActive,
      ),
      _server('C', domain, const []),
    ]);
    final address = await TautulliConnectionAdapter(
      settings: settings,
      logging: _Logging(),
    ).buildImageUrl(id, img: '/a');
    await ImageFileService(settings).get('${address.data}', headers: {...cacheHeaders, ..._headersOfA});
  }

  test('the selected server gets its own headers', () async {
    await load('A');
    expect(received.value('Authorization'), 'Basic A');
    expect(received.value('X-Only-A'), 'a');
  });

  for (final primaryActive in [true, false]) {
    test('another server gets its own headers and none of the selected one, primary: $primaryActive', () async {
      await load('B', primaryActive: primaryActive);
      expect(received.value('Authorization'), 'Basic B');
      expect(received.value('X-Only-A'), null);
    });
  }

  test('a server without custom headers gets none', () async {
    await load('C');
    expect(received.value('Authorization'), null);
    expect(received.value('X-Only-A'), null);
  });

  for (final (name, path) in [
    ('outside Tautulli', '/users/avatar?c=1'),
    ('whose query is not UTF-8', '/avatar.png?name=Andr%E9'),
    ('with the token of a removed server', '/api/v2?apikey=removed'),
  ]) {
    test('an address $name loads without custom headers', () async {
      final settings = _Settings([
        _server('A', domain, const [CustomHeaderModel(key: 'Authorization', value: 'Basic A')]),
      ]);
      await ImageFileService(settings).get('http://$domain$path', headers: _headersOfA);
      expect(received.value('Authorization'), null);
      expect(received.value('X-Only-A'), null);
    });
  }

  test('the header the cache adds is kept', () async {
    await load('B', cacheHeaders: {'if-none-match': 'etag'});
    expect(received.value('if-none-match'), 'etag');
  });
}
