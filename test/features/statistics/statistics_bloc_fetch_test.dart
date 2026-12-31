import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/bloc_status.dart';
import 'package:tautulli_remote/core/types/tautulli_types.dart';
import 'package:tautulli_remote/features/image_url/domain/usecases/image_url.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:tautulli_remote/features/statistics/data/models/statistic_data_model.dart';
import 'package:tautulli_remote/features/statistics/data/models/statistic_model.dart';
import 'package:tautulli_remote/features/statistics/domain/usecases/statistics.dart';
import 'package:tautulli_remote/features/statistics/presentation/bloc/statistics_bloc.dart';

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

class _ImageUrl extends Fake implements ImageUrl {}

class _SettingsBloc extends Fake implements SettingsBloc {
  @override
  void add(SettingsEvent event) {}
}

/// Answers each request with one Top Movies row whose count is the request's time range, once the test completes
/// that request's [Completer].
class _Statistics extends Fake implements Statistics {
  final List<Completer<void>> pending = [];

  @override
  Future<Either<Failure, Tuple2<List<StatisticModel>, bool>>> getStatistics({
    required String tautulliId,
    bool? grouping,
    int? timeRange,
    PlayMetricType? statsType,
    int? statsStart,
    int? statsCount,
    StatIdType? statId,
  }) async {
    final completer = Completer<void>();
    pending.add(completer);
    await completer.future;
    return Right(
      Tuple2([
        StatisticModel(
          statIdType: StatIdType.topMovies,
          stats: [StatisticDataModel(count: timeRange)],
        ),
      ], true),
    );
  }
}

StatisticsFetched _fetch({int timeRange = 30, bool freshFetch = false}) => StatisticsFetched(
  server: _server,
  timeRange: timeRange,
  statsType: PlayMetricType.plays,
  freshFetch: freshFetch,
);

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 200));

Future<void> _answer(_Statistics statistics, int request) async {
  statistics.pending[request].complete();
  await _settle();
}

void main() {
  late _Statistics statistics;
  late StatisticsBloc bloc;

  setUp(() {
    statCache.clear();
    tautulliIdCache = null;
    hasReachedMaxCache = {};
    statsTypeCache = null;
    timeRangeCache = null;
    statistics = _Statistics();
    bloc = StatisticsBloc(
      statistics: statistics,
      imageUrl: _ImageUrl(),
      logging: _Logging(),
      settingsBloc: _SettingsBloc(),
    );
  });

  tearDown(() => bloc.close());

  List<StatisticDataModel> topMovies() =>
      bloc.state.statList.firstWhere((stat) => stat.statIdType == StatIdType.topMovies).stats;

  test('an older reply does not replace a newer time range', () async {
    bloc.add(_fetch(freshFetch: true));
    await _settle();
    bloc.add(_fetch(timeRange: 7, freshFetch: true));
    await _settle();
    await _answer(statistics, 1);
    await _answer(statistics, 0);

    expect(bloc.state.status, BlocStatus.success);
    expect(topMovies().map((stat) => stat.count), [7]);
  });

  test('a time range change made while loading more drops the extra rows', () async {
    bloc.add(_fetch(freshFetch: true));
    await _settle();
    await _answer(statistics, 0);
    bloc.add(const StatisticsFetchMore(statIdType: StatIdType.topMovies));
    await _settle();
    bloc.add(_fetch(timeRange: 7, freshFetch: true));
    await _settle();
    await _answer(statistics, 2);
    await _answer(statistics, 1);

    expect(statistics.pending, hasLength(3));
    expect(topMovies().map((stat) => stat.count), [7]);
  });
}
