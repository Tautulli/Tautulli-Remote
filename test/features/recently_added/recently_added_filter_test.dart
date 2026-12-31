import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/api/tautulli_connection_adapter.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/helpers/recently_added_filter_helper.dart';
import 'package:tautulli_remote/core/types/media_type.dart';
import 'package:tautulli_remote/features/image_url/domain/usecases/image_url.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/recently_added/data/datasources/recently_added_data_source.dart';
import 'package:tautulli_remote/features/recently_added/data/models/recently_added_model.dart';
import 'package:tautulli_remote/features/recently_added/domain/usecases/recently_added.dart';
import 'package:tautulli_remote/features/recently_added/presentation/bloc/recently_added_bloc.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';

ServerModel _server(String domain) => ServerModel(
  id: 1,
  sortIndex: 0,
  plexName: 'Test',
  plexIdentifier: 'plex',
  tautulliId: 'tautulli',
  primaryConnectionAddress: 'http://$domain',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: domain,
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: const [],
);

class _Settings extends Fake implements Settings {
  final ServerModel server;

  _Settings(this.server);

  @override
  Future<ServerModel?> getServerByTautulliId(String tautulliId) async => server;

  @override
  List<int> getCustomCertHashList() => [];

  @override
  int getServerTimeout() => 5;
}

class _Logging extends Fake implements Logging {}

class _SettingsBloc extends Fake implements SettingsBloc {
  @override
  void add(SettingsEvent event) {}
}

class _ImageUrl extends Fake implements ImageUrl {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Either<Failure, Tuple2<Uri, bool>>>.value(Right(Tuple2(Uri(), true)));
}

class _RecentlyAdded extends Fake implements RecentlyAdded {
  int requests = 0;

  @override
  Future<Either<Failure, Tuple2<List<RecentlyAddedModel>, bool>>> getRecentlyAdded({
    required String tautulliId,
    required int count,
    int? start,
    Set<MediaType> mediaTypes = const {},
    int? sectionId,
  }) async {
    requests++;
    return Right(Tuple2(List.generate(count, (i) => RecentlyAddedModel(ratingKey: i)), true));
  }
}

void main() {
  test('stored filters carry over, and all or none selected is no filter', () {
    expect(RecentlyAddedFilterHelper.fromSetting('all'), isEmpty);
    expect(RecentlyAddedFilterHelper.fromSetting('other_video'), {MediaType.otherVideo});
    expect(RecentlyAddedFilterHelper.fromSetting('movie,show'), {MediaType.movie, MediaType.show});
    expect(RecentlyAddedFilterHelper.toSetting({MediaType.movie, MediaType.show}), 'movie,show');
    expect(RecentlyAddedFilterHelper.toSetting({}), 'all');
    expect(RecentlyAddedFilterHelper.normalize(RecentlyAddedFilterHelper.mediaTypes.keys.toSet()), isEmpty);
    expect(RecentlyAddedFilterHelper.normalize({}), isEmpty);
    expect(RecentlyAddedFilterHelper.normalize({MediaType.show}), {MediaType.show});
  });

  test('several types are requested one by one and combined with the newest first', () async {
    const addedAt = {
      'movie': [50, 20, 10],
      'show': [40, 30, 5],
    };
    final requested = <String?>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      final mediaType = request.uri.queryParameters['media_type'];
      requested.add(mediaType);
      request.response
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'response': {
              'result': 'success',
              'message': null,
              'data': {
                'recently_added': [
                  for (final seconds in addedAt[mediaType] ?? [1])
                    {'media_type': mediaType ?? 'movie', 'added_at': '$seconds', 'rating_key': '$seconds'},
                ],
              },
            },
          }),
        )
        ..close();
    });
    final dataSource = RecentlyAddedDataSourceImpl(
      adapter: TautulliConnectionAdapter(
        settings: _Settings(_server('127.0.0.1:${server.port}')),
        logging: _Logging(),
      ),
    );

    final several = await dataSource.getRecentlyAdded(
      tautulliId: 'tautulli',
      count: 4,
      mediaTypes: {MediaType.movie, MediaType.show},
    );
    expect(requested, unorderedEquals(['movie', 'show']));
    expect(several.value1.map((item) => item.ratingKey), [50, 40, 30, 20]);

    requested.clear();
    await dataSource.getRecentlyAdded(tautulliId: 'tautulli', count: 4);
    expect(requested, [null]);
  });

  for (final (name, mediaTypes, pages) in [
    ('all types', <MediaType>{}, false),
    ('several types', {MediaType.movie, MediaType.show}, false),
    ('one type', {MediaType.movie}, true),
  ]) {
    test('$name ${pages ? 'loads more' : 'stays at 50'} after returning to the page', () async {
      tautulliIdCache = null;
      recentlyAddedCache = {};
      hasReachedMaxCache = false;
      final recentlyAdded = _RecentlyAdded();

      RecentlyAddedBloc openPage() {
        final bloc = RecentlyAddedBloc(
          recentlyAdded: recentlyAdded,
          imageUrl: _ImageUrl(),
          logging: _Logging(),
          settingsBloc: _SettingsBloc(),
        );
        addTearDown(bloc.close);
        return bloc;
      }

      Future<void> fetch(RecentlyAddedBloc bloc) async {
        bloc.add(RecentlyAddedFetched(server: _server('unused'), mediaTypes: mediaTypes));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }

      await fetch(openPage());
      final secondVisit = openPage();
      await fetch(secondVisit);
      expect(recentlyAdded.requests, 1);
      await fetch(secondVisit);
      expect(recentlyAdded.requests, pages ? 2 : 1);
      expect(secondVisit.state.recentlyAdded, hasLength(50));
    });
  }
}
