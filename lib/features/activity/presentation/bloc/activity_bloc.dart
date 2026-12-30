import 'dart:async';
import 'dart:math';

import 'package:bloc/bloc.dart';
import 'package:clock/clock.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/database/data/models/server_model.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/helpers/demo_data_helper.dart';
import '../../../../core/helpers/failure_helper.dart';
import '../../../../core/helpers/home_widget_helper.dart';
import '../../../../core/helpers/playback_estimate_helper.dart';
import '../../../../core/types/bloc_status.dart';
import '../../../../core/types/location.dart';
import '../../../../core/types/playback_state.dart';
import '../../../../core/types/stream_decision.dart';
import '../../../image_url/domain/usecases/image_url.dart';
import '../../../logging/domain/usecases/logging.dart';
import '../../../settings/domain/usecases/settings.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../data/models/activity_model.dart';
import '../../data/models/server_activity_model.dart';
import '../../domain/usecases/activity.dart';

part 'activity_event.dart';
part 'activity_state.dart';

typedef _SessionKey = (String tautulliId, String? sessionId, int? sessionKey);

class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final Activity activity;
  final ImageUrl imageUrl;
  final Logging logging;
  final Settings settings;
  final SettingsBloc settingsBloc;

  Timer? _timer;

  /// Moves playing sessions forward each second while auto refresh is on.
  Timer? _tickTimer;

  /// The tick timer's tick count when it last moved the sessions, and when that was.
  int _ticks = 0;
  DateTime _tickedAt = clock.now();

  /// Refreshes once a terminated stream has had time to end.
  Timer? _terminationRefreshTimer;

  /// When each server's activity last loaded, by Tautulli ID.
  final Map<String, DateTime> _loadedAt = {};

  /// Position estimates for the sessions that are playing.
  final Map<_SessionKey, PlaybackEstimate> _estimates = {};

  final List<ServerActivityModel> _serverActivityListCache = [];
  late List<ServerModel> _serverListCache;
  late bool _multiserverCache;
  String? _activeServerIdCache;
  bool _freshFetch = true;

  ActivityBloc({
    required this.activity,
    required this.imageUrl,
    required this.logging,
    required this.settings,
    required this.settingsBloc,
  }) : super(
         ActivityState(
           serverActivityList: const [],
           freshFetch: true,
           lastAutoRefresh: DateTime.now(),
         ),
       ) {
    on<ActivityFetched>(_onActivityFetched);
    on<ActivityLoadServer>(_onActivityLoadServer);
    on<ActivityAutoRefreshStart>(_onActivityAutoRefreshStart);
    on<ActivityAutoRefreshStop>(_onActivityAutoRefreshStop);
    on<ActivityTicked>(_onActivityTicked);
    on<ActivityTerminationSent>(_onActivityTerminationSent);
  }

  Future<void> _onActivityFetched(
    ActivityFetched event,
    Emitter<ActivityState> emit,
  ) async {
    if (event.freshFetch) _freshFetch = true;

    if (event.serverList.isNotEmpty) {
      _serverListCache = event.serverList;
      _multiserverCache = event.multiserver;

      _addNewServers(event.serverList);

      _verifyActiveServerId(event.serverList, event.activeServerId);
      // Only the active server refreshes in single server mode, so stop moving the others.
      if (!event.multiserver) _estimates.removeWhere((key, _) => key.$1 != _activeServerIdCache);

      _removeOldServers(event.serverList);

      _updateServerSortIndex(event.serverList);

      _serverActivityListCache.sort(
        (a, b) => a.sortIndex.compareTo(b.sortIndex),
      );

      emit(
        state.copyWith(
          serverActivityList: [..._serverActivityListCache],
          freshFetch: _freshFetch,
          lastAutoRefresh: event.autoRefresh ? DateTime.now() : state.lastAutoRefresh,
        ),
      );

      if (event.multiserver) {
        for (ServerActivityModel serverActivityModel in _serverActivityListCache) {
          // Exclude servers already in the process of loading activity
          if (serverActivityModel.status != BlocStatus.inProgress) {
            // Set status to inProgress
            final index = _serverActivityListCache.indexWhere((e) => e.tautulliId == serverActivityModel.tautulliId);
            _serverActivityListCache[index] = serverActivityModel.copyWith(status: BlocStatus.inProgress);

            emit(
              state.copyWith(
                serverActivityList: [..._serverActivityListCache],
                freshFetch: _freshFetch,
                lastAutoRefresh: event.autoRefresh ? DateTime.now() : state.lastAutoRefresh,
              ),
            );

            _loadServer(
              serverActivityModel: serverActivityModel,
            );
          }
        }
      } else {
        final activeServerIndex = _serverActivityListCache.indexWhere(
          (server) => server.tautulliId == _activeServerIdCache,
        );

        if (activeServerIndex != -1) {
          // Update status to inProgress
          _serverActivityListCache[activeServerIndex] = _serverActivityListCache[activeServerIndex].copyWith(
            status: BlocStatus.inProgress,
          );

          emit(
            state.copyWith(
              serverActivityList: [..._serverActivityListCache],
              freshFetch: _freshFetch,
              lastAutoRefresh: event.autoRefresh ? DateTime.now() : state.lastAutoRefresh,
            ),
          );

          _loadServer(
            serverActivityModel: _serverActivityListCache[activeServerIndex],
          );
        }
      }

      add(ActivityAutoRefreshStart());
    }
  }

  void _addNewServers(List<ServerModel> serverList) {
    for (ServerModel server in serverList) {
      final bool serverExistsInCache =
          _serverActivityListCache.indexWhere((e) => e.tautulliId == server.tautulliId) != -1 ? true : false;

      if (!serverExistsInCache) {
        _serverActivityListCache.add(
          ServerActivityModel(
            sortIndex: server.sortIndex,
            serverName: serverDisplayName(server),
            tautulliId: server.tautulliId,
            status: BlocStatus.initial,
            activityList: const [],
            copyCount: 0,
            directPlayCount: 0,
            transcodeCount: 0,
            lanBandwidth: 0,
            wanBandwidth: 0,
          ),
        );
      }
    }
  }

  void _verifyActiveServerId(List<ServerModel> serverList, String activeServerId) {
    // Set active server
    final ServerModel activeServer = serverList.firstWhere(
      (server) => server.tautulliId == activeServerId,
      orElse: () => serverList.first,
    );
    // Set active server if null
    _activeServerIdCache ??= activeServer.tautulliId;

    final activeServerIndex = _serverActivityListCache.indexWhere(
      (server) => server.tautulliId == activeServer.tautulliId,
    );
    // Clear activityList if active server was changed
    if (_activeServerIdCache != activeServer.tautulliId && activeServerIndex != -1) {
      _serverActivityListCache[activeServerIndex] = _serverActivityListCache[activeServerIndex].copyWith(
        activityList: [],
      );
    }

    _activeServerIdCache = activeServer.tautulliId;
  }

  void _removeOldServers(List<ServerModel> serverList) {
    _serverActivityListCache.removeWhere(
      (serverActivityModel) =>
          serverList.indexWhere((server) => server.tautulliId == serverActivityModel.tautulliId) == -1,
    );
  }

  void _updateServerSortIndex(List<ServerModel> serverList) {
    for (ServerActivityModel serverActivityModel in _serverActivityListCache) {
      final int serverIndex = _serverActivityListCache.indexOf(serverActivityModel);
      final int sortIndex = serverList
          .firstWhere((server) => server.tautulliId == serverActivityModel.tautulliId)
          .sortIndex;

      _serverActivityListCache[serverIndex] = _serverActivityListCache[serverIndex].copyWith(sortIndex: sortIndex);
    }
  }

  void _loadServer({
    required ServerActivityModel serverActivityModel,
  }) {
    activity
        .getActivity(
          tautulliId: serverActivityModel.tautulliId,
        )
        .then(
          (failureOrActivity) {
            // When a quick action is used it is possible for the app to request activity before closing bloc and navigating
            // to a new page. This cases a StateError which is caught and the status is set to success to avoid the server
            // being stuck in inProgress
            try {
              add(
                ActivityLoadServer(
                  tautulliId: serverActivityModel.tautulliId,
                  serverName: serverActivityModel.serverName,
                  failureOrActivity: failureOrActivity,
                ),
              );
            } catch (_) {
              final int index = _serverActivityListCache.indexWhere(
                (server) => server.tautulliId == serverActivityModel.tautulliId,
              );
              if (index == -1) return;

              _serverActivityListCache[index] = _serverActivityListCache[index].copyWith(
                status: BlocStatus.success,
                activityList: [],
              );
            }
          },
        );

    _freshFetch = false;
  }

  Future<void> _onActivityLoadServer(
    ActivityLoadServer event,
    Emitter<ActivityState> emit,
  ) async {
    final int index = _serverActivityListCache.indexWhere((server) => server.tautulliId == event.tautulliId);

    // The server can be evicted by _removeOldServers while its request is in
    // flight. Still emit below, so freshFetch propagates.
    if (index != -1) {
      await event.failureOrActivity.fold(
        (failure) async {
          logging.error('Activity :: Failed to fetch activity for ${event.serverName} [$failure]');

          _serverActivityListCache[index] = _serverActivityListCache[index].copyWith(
            status: BlocStatus.failure,
            activityList: [],
            failure: failure,
            failureMessage: FailureHelper.mapFailureToMessage(failure),
            failureSuggestion: FailureHelper.mapFailureToSuggestion(failure),
          );
        },
        (activity) async {
          settingsBloc.add(
            SettingsUpdatePrimaryActive(
              tautulliId: event.tautulliId,
              primaryActive: activity.value2,
            ),
          );

          // Add posters to activity models
          List<ActivityModel> activityListWithUris = await _activityModelsWithPosterUris(
            activityList: activity.value1,
            tautulliId: event.tautulliId,
          );

          // Keep each session's estimate from the last load, unless that load was too long ago for it to still be
          // close, as after failed refreshes. Sessions no longer playing lose theirs.
          final now = clock.now();
          final sinceLastLoad = now.difference(_loadedAt[event.tautulliId] ?? now);
          _loadedAt[event.tautulliId] = now;
          final previous = sinceLastLoad <= Duration(seconds: settings.getRefreshRate() * 2)
              ? {..._estimates}
              : <_SessionKey, PlaybackEstimate>{};
          _estimates.removeWhere((key, _) => key.$1 == event.tautulliId);
          activityListWithUris = [
            for (final item in activityListWithUris) _estimated(event.tautulliId, item, previous, now, sinceLastLoad),
          ];

          int copyCount = 0;
          int directPlayCount = 0;
          int transcodeCount = 0;
          int lanBandwidth = 0;
          int wanBandwidth = 0;

          for (int i = 0; i < activityListWithUris.length; i++) {
            if (activityListWithUris[i].transcodeDecision == StreamDecision.directPlay) directPlayCount += 1;
            if (activityListWithUris[i].transcodeDecision == StreamDecision.copy) {
              copyCount += 1;
            }
            if (activityListWithUris[i].transcodeDecision == StreamDecision.transcode) transcodeCount += 1;

            if (activityListWithUris[i].bandwidth != null) {
              if (activityListWithUris[i].location == Location.lan) {
                lanBandwidth += activityListWithUris[i].bandwidth!;
              } else {
                wanBandwidth += activityListWithUris[i].bandwidth!;
              }
            }
          }

          _serverActivityListCache[index] = _serverActivityListCache[index].copyWith(
            status: BlocStatus.success,
            activityList: activityListWithUris,
            copyCount: copyCount,
            directPlayCount: directPlayCount,
            transcodeCount: transcodeCount,
            lanBandwidth: lanBandwidth,
            wanBandwidth: wanBandwidth,
          );
        },
      );
    }

    emit(
      state.copyWith(
        serverActivityList: [..._serverActivityListCache],
        freshFetch: _freshFetch,
      ),
    );

    unawaited(HomeWidgetHelper.reloadIfChanged(_homeWidgetSignature()));
  }

  /// What the Home Screen widget shows, for [HomeWidgetHelper.reloadIfChanged]:
  /// each successfully loaded server's streams and their play state.
  String _homeWidgetSignature() {
    return [
      for (final server in _serverActivityListCache)
        if (server.status == BlocStatus.success)
          '${server.tautulliId}:${[for (final a in server.activityList) '${a.sessionKey ?? a.sessionId}/${a.state?.name}'].join(',')}',
    ].join(';');
  }

  Future<void> _onActivityAutoRefreshStart(
    ActivityAutoRefreshStart event,
    Emitter<ActivityState> emit,
  ) async {
    _timer?.cancel();

    final refreshRate = settings.getRefreshRate();

    if (refreshRate > 0) {
      _timer = Timer.periodic(Duration(seconds: refreshRate), (_) => _refresh(autoRefresh: true));
      if (_tickTimer?.isActive != true) {
        _ticks = 0;
        _tickedAt = clock.now();
        _tickTimer = Timer.periodic(const Duration(seconds: 1), (timer) => add(ActivityTicked(timer.tick)));
      }
    } else {
      _stopTicking();
    }
  }

  Future<void> _onActivityAutoRefreshStop(
    ActivityAutoRefreshStop event,
    Emitter<ActivityState> emit,
  ) async {
    _timer?.cancel();
    _terminationRefreshTimer?.cancel();
    _stopTicking();
  }

  void _onActivityTerminationSent(
    ActivityTerminationSent event,
    Emitter<ActivityState> emit,
  ) {
    _terminationRefreshTimer?.cancel();
    _terminationRefreshTimer = Timer(const Duration(seconds: 5), _refresh);
  }

  void _refresh({bool autoRefresh = false}) {
    final activeServerId = _activeServerIdCache;
    if (activeServerId == null) return;
    add(
      ActivityFetched(
        serverList: _serverListCache,
        multiserver: _multiserverCache,
        activeServerId: activeServerId,
        autoRefresh: autoRefresh,
      ),
    );
  }

  void _stopTicking() {
    _tickTimer?.cancel();
    _estimates.clear();
  }

  /// Each second, counts every estimated session forward, by more than a second when ticks were missed.
  void _onActivityTicked(
    ActivityTicked event,
    Emitter<ActivityState> emit,
  ) {
    final ticks = event.tick - _ticks;
    _ticks = event.tick;
    _tickedAt = clock.now();
    if (_estimates.isEmpty) return;
    for (final estimate in _estimates.values) {
      estimate.count(ticks);
    }

    for (int i = 0; i < _serverActivityListCache.length; i++) {
      final server = _serverActivityListCache[i];
      _serverActivityListCache[i] = server.copyWith(
        activityList: [
          for (final item in server.activityList)
            if (_estimates[(server.tautulliId, item.sessionId, item.sessionKey)] case final estimate?)
              _withViewOffset(item, estimate.position)
            else
              item,
        ],
      );
    }

    emit(state.copyWith(serverActivityList: [..._serverActivityListCache]));
  }

  /// Passes a playing session's report to its estimate, creating one if it has none, and returns the session at the
  /// estimated position. Other sessions, and all sessions when auto refresh is off, are returned as reported.
  ActivityModel _estimated(
    String tautulliId,
    ActivityModel activity,
    Map<_SessionKey, PlaybackEstimate> previous,
    DateTime now,
    Duration sinceLastLoad,
  ) {
    if (_tickTimer?.isActive != true || !_isTicking(activity)) return activity;

    final key = (tautulliId, activity.sessionId, activity.sessionKey);
    final sinceTick = now.difference(_tickedAt);
    final estimate = _estimates[key] =
        previous[key] ??
        PlaybackEstimate(activity.viewOffset!, Duration(seconds: settings.getRefreshRate()), sinceTick);
    estimate.report(activity.viewOffset!, sinceLastLoad, sinceTick);

    return _withViewOffset(activity, estimate.position);
  }

  bool _isTicking(ActivityModel activity) =>
      activity.state == PlaybackState.playing &&
      activity.live != true &&
      activity.viewOffset != null &&
      (activity.playbackDuration?.inMilliseconds ?? 0) > 0;

  ActivityModel _withViewOffset(ActivityModel activity, int viewOffset) {
    final length = activity.playbackDuration!.inMilliseconds;
    final clampedOffset = min(viewOffset, length);

    return activity.copyWith(
      viewOffset: clampedOffset,
      progressPercent: (clampedOffset / length * 100).round(),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _tickTimer?.cancel();
    _terminationRefreshTimer?.cancel();
    return super.close();
  }

  Future<List<ActivityModel>> _activityModelsWithPosterUris({
    required List<ActivityModel> activityList,
    required String tautulliId,
  }) async {
    List<ActivityModel> activityWithImages = [];

    for (ActivityModel activity in activityList) {
      Uri? imageUri;
      Uri? parentImageUri;
      Uri? grandparentImageUri;

      if (activity.thumb != null || activity.ratingKey != null) {
        final failureOrImageUrl = await imageUrl.getImageUrl(
          tautulliId: tautulliId,
          img: activity.thumb,
          ratingKey: activity.ratingKey,
        );

        await failureOrImageUrl.fold(
          (failure) async {
            logging.error(
              'Activity :: Failed to fetch image url for ${activity.title} [$failure]',
            );
          },
          (imageUriTuple) async {
            settingsBloc.add(
              SettingsUpdatePrimaryActive(
                tautulliId: tautulliId,
                primaryActive: imageUriTuple.value2,
              ),
            );

            imageUri = imageUriTuple.value1;
          },
        );
      }

      if (activity.parentThumb != null || activity.parentRatingKey != null) {
        final failureOrParentImageUrl = await imageUrl.getImageUrl(
          tautulliId: tautulliId,
          img: activity.parentThumb,
          ratingKey: activity.parentRatingKey,
        );

        await failureOrParentImageUrl.fold(
          (failure) async {
            logging.error(
              'Activity :: Failed to fetch parent image url for ${activity.title} [$failure]',
            );
          },
          (imageUriTuple) async {
            settingsBloc.add(
              SettingsUpdatePrimaryActive(
                tautulliId: tautulliId,
                primaryActive: imageUriTuple.value2,
              ),
            );

            parentImageUri = imageUriTuple.value1;
          },
        );
      }

      if (activity.grandparentThumb != null || activity.grandparentRatingKey != null) {
        final failureOrGrandparentImageUrl = await imageUrl.getImageUrl(
          tautulliId: tautulliId,
          img: activity.grandparentThumb,
          // Live TV has no grandparent key, and Tautulli 2.19+ only proxies its web images with a matching key.
          ratingKey: activity.grandparentRatingKey ?? activity.ratingKey,
        );

        await failureOrGrandparentImageUrl.fold(
          (failure) async {
            logging.error(
              'Activity :: Failed to fetch grandparent image url for ${activity.title} [$failure]',
            );
          },
          (imageUriTuple) async {
            settingsBloc.add(
              SettingsUpdatePrimaryActive(
                tautulliId: tautulliId,
                primaryActive: imageUriTuple.value2,
              ),
            );

            grandparentImageUri = imageUriTuple.value1;
          },
        );
      }

      activityWithImages.add(
        activity.copyWith(
          imageUri: imageUri,
          parentImageUri: parentImageUri,
          grandparentImageUri: grandparentImageUri,
        ),
      );
    }

    return activityWithImages;
  }
}
