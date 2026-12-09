import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/bloc_status.dart';
import 'package:tautulli_remote/features/history/data/models/history_model.dart';
import 'package:tautulli_remote/features/history/domain/usecases/history.dart';
import 'package:tautulli_remote/features/history/presentation/bloc/history_bloc.dart';
import 'package:tautulli_remote/features/image_url/domain/usecases/image_url.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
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

/// Answers each request with 25 rows once the test completes its [Completer].
class _History extends Fake implements History {
  final List<String?> mediaTypes = [];
  final List<String> servers = [];
  final List<Completer<void>> pending = [];

  @override
  Future<Either<Failure, Tuple2<List<HistoryModel>, bool>>> getHistory({
    required String tautulliId,
    bool? grouping,
    bool? includeActivity,
    String? user,
    int? userId,
    int? ratingKey,
    int? parentRatingKey,
    int? grandparentRatingKey,
    DateTime? startDate,
    DateTime? before,
    DateTime? after,
    int? sectionId,
    String? mediaType,
    String? transcodeDecision,
    String? guid,
    String? orderColumn,
    String? orderDir,
    int? start,
    int? length,
    String? search,
  }) async {
    mediaTypes.add(mediaType);
    servers.add(tautulliId);
    final completer = Completer<void>();
    pending.add(completer);
    await completer.future;
    return Right(Tuple2(List.generate(25, (i) => HistoryModel(id: i)), true));
  }
}

HistoryFetched _fetch({ServerModel server = _server, bool movies = true, bool freshFetch = false}) => HistoryFetched(
  server: server,
  userId: -1,
  movieMediaType: movies,
  episodeMediaType: true,
  trackMediaType: true,
  liveMediaType: true,
  directPlayDecision: true,
  directStreamDecision: true,
  transcodeDecision: true,
  freshFetch: freshFetch,
);

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 200));

Future<void> _answerAll(_History history) async {
  for (final request in history.pending) {
    if (!request.isCompleted) request.complete();
  }
  await _settle();
}

void main() {
  late _History history;
  late HistoryBloc bloc;

  setUp(() {
    historyCache.clear();
    tautulliIdCache = null;
    hasReachedMaxCache = false;
    history = _History();
    bloc = HistoryBloc(history: history, imageUrl: _ImageUrl(), logging: _Logging(), settingsBloc: _SettingsBloc());
  });

  tearDown(() => bloc.close());

  test('a full page of results is shown', () async {
    bloc.add(_fetch(freshFetch: true));
    await _settle();
    await _answerAll(history);

    expect(bloc.state.status, BlocStatus.success);
    expect(bloc.state.history, hasLength(25));
  });

  test('a filter change made while a fetch runs replaces that fetch', () async {
    bloc.add(_fetch(freshFetch: true));
    await _settle();
    bloc.add(_fetch(movies: false, freshFetch: true));
    await _settle();
    await _answerAll(history);

    expect(history.mediaTypes, ['movie, episode, track, live', 'episode, track, live']);
    expect(bloc.state.status, BlocStatus.success);
    expect(bloc.state.history, hasLength(25));
  });

  test('a server change made while a fetch runs replaces that fetch', () async {
    bloc.add(_fetch(freshFetch: true));
    await _settle();
    bloc.add(_fetch(server: _server.copyWith(tautulliId: 'other')));
    await _settle();
    await _answerAll(history);

    expect(history.servers, ['tautulli', 'other']);
    expect(bloc.state.history, hasLength(25));
  });

  test('loading more while a fetch runs is ignored', () async {
    bloc.add(_fetch(freshFetch: true));
    await _settle();
    bloc.add(_fetch());
    await _settle();
    await _answerAll(history);

    expect(history.servers, hasLength(1));
    expect(bloc.state.history, hasLength(25));
  });
}
