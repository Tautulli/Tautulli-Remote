import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/api/tautulli_connection_adapter.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/helpers/cache_helper.dart';
import 'package:tautulli_remote/features/history/data/datasources/history_data_source.dart';
import 'package:tautulli_remote/features/history/data/models/history_model.dart';
import 'package:tautulli_remote/features/history/domain/usecases/history.dart';
import 'package:tautulli_remote/features/history/presentation/bloc/history_bloc.dart';
import 'package:tautulli_remote/features/image_url/domain/usecases/image_url.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';

class _Settings extends Fake implements Settings {
  final String domain;
  bool showArchivedData = false;

  _Settings(this.domain);

  @override
  Future<ServerModel?> getServerByTautulliId(String tautulliId) async => ServerModel(
    sortIndex: 0,
    plexName: 'Plex',
    plexIdentifier: 'plex',
    tautulliId: tautulliId,
    primaryConnectionAddress: 'http://$domain',
    primaryConnectionProtocol: 'http',
    primaryConnectionDomain: domain,
    deviceToken: 'token',
    primaryActive: true,
    pushRegistered: false,
    plexPass: false,
    customHeaders: const [],
  );

  @override
  List<int> getCustomCertHashList() => [];

  @override
  int getServerTimeout() => 5;

  @override
  bool getShowArchivedData() => showArchivedData;
}

class _Logging extends Fake implements Logging {}

class _History extends Fake implements History {}

class _ImageUrl extends Fake implements ImageUrl {}

class _SettingsBloc extends Fake implements SettingsBloc {}

void main() {
  test('include_archived is sent only when the setting is on', () async {
    final sent = <String?>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      sent.add(request.uri.queryParameters['include_archived']);
      request.response
        ..headers.contentType = ContentType.json
        ..write('{"response": {"result": "success", "message": null, "data": {"data": []}}}')
        ..close();
    });

    final settings = _Settings('127.0.0.1:${server.port}');
    final dataSource = HistoryDataSourceImpl(
      adapter: TautulliConnectionAdapter(settings: settings, logging: _Logging()),
    );

    await dataSource.getHistory(tautulliId: 'tautulli');
    settings.showArchivedData = true;
    await dataSource.getHistory(tautulliId: 'tautulli');

    expect(sent, [null, '1']);
  });

  test('a page can be opened again after the caches are cleared', () async {
    tautulliIdCache = 'tautulli';
    userIdCache = 1;
    historyCache['tautulli'] = [
      HistoryModel.fromJson(const {'watched_status': 0}),
    ];
    hasReachedMaxCache = true;

    clearArchivableCaches();

    final bloc = HistoryBloc(
      history: _History(),
      imageUrl: _ImageUrl(),
      logging: _Logging(),
      settingsBloc: _SettingsBloc(),
    );
    addTearDown(bloc.close);
    expect(bloc.state.history, isEmpty);
    expect(bloc.state.hasReachedMax, isFalse);
    expect(bloc.state.userId, isNull);
  });
}
