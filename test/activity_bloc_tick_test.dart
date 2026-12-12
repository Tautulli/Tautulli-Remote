import 'package:dartz/dartz.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/core/error/failure.dart';
import 'package:tautulli_remote/core/types/playback_state.dart';
import 'package:tautulli_remote/features/activity/data/models/activity_model.dart';
import 'package:tautulli_remote/features/activity/domain/usecases/activity.dart';
import 'package:tautulli_remote/features/activity/presentation/bloc/activity_bloc.dart';
import 'package:tautulli_remote/features/image_url/domain/usecases/image_url.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';
import 'package:tautulli_remote/features/settings/domain/usecases/settings.dart';
import 'package:tautulli_remote/features/settings/presentation/bloc/settings_bloc.dart';

ServerModel _server(int id, String tautulliId) => ServerModel(
  id: id,
  sortIndex: id,
  plexName: tautulliId,
  plexIdentifier: tautulliId,
  tautulliId: tautulliId,
  primaryConnectionAddress: 'http://$tautulliId',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: tautulliId,
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: const [],
);

final _servers = [_server(0, 'a'), _server(1, 'b')];

const _hour = Duration(hours: 1);

ActivityModel _playing(int viewOffset) =>
    ActivityModel(sessionKey: 1, state: PlaybackState.playing, viewOffset: viewOffset, duration: _hour);

const _sessions = [
  ActivityModel(sessionKey: 1, state: PlaybackState.playing, viewOffset: 60000, duration: _hour, progressPercent: 2),
  ActivityModel(sessionKey: 2, state: PlaybackState.paused, viewOffset: 60000, duration: _hour, progressPercent: 2),
  ActivityModel(
    sessionKey: 3,
    state: PlaybackState.playing,
    viewOffset: 3599500,
    duration: _hour,
    progressPercent: 100,
  ),
  ActivityModel(sessionKey: 4, state: PlaybackState.playing, viewOffset: 60000, duration: _hour, live: true),
];

class _Activity extends Fake implements Activity {
  final Map<String, List<ActivityModel>> sessions = {};

  @override
  Future<Either<Failure, Tuple2<List<ActivityModel>, bool>>> getActivity({
    required String tautulliId,
    int? sessionKey,
    String? sessionId,
  }) async => Right(Tuple2(sessions[tautulliId] ?? const [], true));
}

class _Settings extends Fake implements Settings {
  final int refreshRate;

  _Settings(this.refreshRate);

  @override
  int getRefreshRate() => refreshRate;
}

class _ImageUrl extends Fake implements ImageUrl {}

class _Logging extends Fake implements Logging {}

class _SettingsBloc extends Fake implements SettingsBloc {
  @override
  void add(SettingsEvent event) {}
}

ActivityFetched _fetch(String activeServerId) =>
    ActivityFetched(serverList: _servers, multiserver: false, activeServerId: activeServerId);

void _withBloc(int refreshRate, void Function(FakeAsync async, ActivityBloc bloc, _Activity activity) body) {
  fakeAsync((async) {
    final activity = _Activity();
    final bloc = ActivityBloc(
      activity: activity,
      imageUrl: _ImageUrl(),
      logging: _Logging(),
      settings: _Settings(refreshRate),
      settingsBloc: _SettingsBloc(),
    );
    body(async, bloc, activity);
    bloc.close();
    async.flushMicrotasks();
  });
}

List<ActivityModel> _sessionsOf(ActivityBloc bloc, String tautulliId) =>
    bloc.state.serverActivityList.firstWhere((server) => server.tautulliId == tautulliId).activityList;

int _offset(ActivityBloc bloc) => _sessionsOf(bloc, 'a').single.viewOffset!;

const _second = Duration(seconds: 1);

void main() {
  test('with auto refresh on, playing sessions advance with the clock and stop at the end', () {
    _withBloc(20, (async, bloc, activity) {
      activity.sessions['a'] = _sessions;
      bloc.add(_fetch('a'));
      async.elapse(_second);

      final sessions = _sessionsOf(bloc, 'a');
      expect(sessions[0].viewOffset, 66000);
      expect(sessions[0].progressPercent, 2);
      expect(sessions[1], _sessions[1]);
      expect(sessions[2].viewOffset, 3600000);
      expect(sessions[2].progressPercent, 100);
      expect(sessions[3], _sessions[3]);
    });
  });

  test('with auto refresh off, nothing advances', () {
    _withBloc(0, (async, bloc, activity) {
      activity.sessions['a'] = _sessions;
      bloc.add(_fetch('a'));
      async.elapse(const Duration(seconds: 5));

      expect(_sessionsOf(bloc, 'a'), _sessions);
    });
  });

  test('counts against the length of the version that is playing', () {
    _withBloc(20, (async, bloc, activity) {
      activity.sessions['a'] = [
        _playing(3599500).copyWith(streamDuration: const Duration(hours: 2), progressPercent: 50),
        _playing(7199500).copyWith(sessionKey: 2, streamDuration: const Duration(hours: 2), progressPercent: 100),
      ];
      bloc.add(_fetch('a'));
      async.elapse(_second);

      final sessions = _sessionsOf(bloc, 'a');
      expect(sessions[0].viewOffset, 3605500);
      expect(sessions[0].progressPercent, 50);
      expect(sessions[1].viewOffset, 7200000);
      expect(sessions[1].progressPercent, 100);
    });
  });

  test('after a short pause between 20 second refreshes, falls back in line within seconds without stepping back', () {
    _withBloc(20, (async, bloc, activity) {
      activity.sessions['a'] = [_playing(60000)];
      bloc.add(_fetch('a'));
      async.flushMicrotasks();

      // Paused at 65000 for three seconds, then reported 75000 ten seconds after resuming.
      activity.sessions['a'] = [_playing(75000)];
      async.elapse(const Duration(seconds: 20));
      expect(_offset(bloc), 85000);

      final offsets = <int>[];
      for (var second = 21; second <= 32; second++) {
        async.elapse(_second);
        offsets.add(_offset(bloc));
      }
      expect(offsets, orderedEquals([...offsets]..sort()));
      expect(offsets.first, 85750);
      expect(offsets.last, 94000);
    });
  });

  test('a seek back between 20 second refreshes steps back at the next refresh', () {
    _withBloc(20, (async, bloc, activity) {
      activity.sessions['a'] = [_playing(60000)];
      bloc.add(_fetch('a'));
      async.flushMicrotasks();

      // Skipped back ten seconds at 72000, eight seconds before the refresh.
      activity.sessions['a'] = [_playing(62000)];
      async.elapse(const Duration(seconds: 20));
      expect(_offset(bloc), 67000);

      async.elapse(_second);
      expect(_offset(bloc), 68000);
    });
  });

  test('switching the active server stops counting the hidden server', () {
    _withBloc(20, (async, bloc, activity) {
      activity.sessions['a'] = [_playing(60000)];
      bloc.add(_fetch('a'));
      async.elapse(const Duration(seconds: 2));
      expect(_offset(bloc), 67000);

      bloc.add(_fetch('b'));
      async.flushMicrotasks();
      final emitted = <ActivityState>[];
      final subscription = bloc.stream.listen(emitted.add);
      async.elapse(const Duration(seconds: 3));

      expect(emitted, isEmpty);
      expect(_offset(bloc), 67000);
      subscription.cancel();
    });
  });

  test('stopping auto refresh drops the count, so the next refresh starts from the report', () {
    _withBloc(20, (async, bloc, activity) {
      activity.sessions['a'] = [_playing(60000)];
      bloc.add(_fetch('a'));
      async.elapse(const Duration(seconds: 3));
      expect(_offset(bloc), 68000);

      bloc.add(ActivityAutoRefreshStop());
      async.elapse(const Duration(seconds: 3));
      expect(_offset(bloc), 68000);

      activity.sessions['a'] = [_playing(61000)];
      bloc.add(_fetch('a'));
      async.flushMicrotasks();
      expect(_offset(bloc), 66000);
    });
  });

  test('a terminate request refreshes activity once, 5 seconds later', () {
    _withBloc(0, (async, bloc, activity) {
      activity.sessions['a'] = [_playing(60000)];
      bloc.add(_fetch('a'));
      async.flushMicrotasks();

      activity.sessions['a'] = [];
      bloc.add(ActivityTerminationSent());
      async.elapse(const Duration(milliseconds: 4900));
      expect(_sessionsOf(bloc, 'a'), hasLength(1));

      async.elapse(const Duration(milliseconds: 100));
      expect(_sessionsOf(bloc, 'a'), isEmpty);
    });
  });
}
