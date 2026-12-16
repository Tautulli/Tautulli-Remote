import 'dart:math';

import 'package:flutter/foundation.dart';

import 'demo_sanitizer.dart';
import 'demo_scenario.dart';

typedef DemoFetch = Future<Object?> Function(String cmd, Map<String, String> params);

/// Adds scripted streams to `get_activity` replies in demo builds. A server gets [counts] streams
/// that play in ways drawn at random from [pool], among those of [types], one of each type first.
/// Each plays the item chosen for it in [items], or else a random recent play of its media type
/// from the server's history, and takes the item's real metadata so titles and posters load. Its
/// user is one who recently played that media type. A nonzero [seed] makes the random picks repeat.
/// Playing streams move forward in real time.
class DemoStreams {
  static var instance = DemoStreams();

  final String mode;
  final List<DemoStream> pool;
  final Map<String, int> counts;
  final Set<String> types;
  final int seed;
  final Map<String, List<String>> items;
  final DateTime Function() now;

  final _sessions = <String, Future<List<_Session>>>{};

  DemoStreams({
    String? mode,
    this.pool = demoStreams,
    Map<String, int>? counts,
    Set<String>? types,
    int? seed,
    Map<String, List<String>>? items,
    DateTime Function()? now,
  }) : mode = mode ?? demoStreamMode,
       seed = seed ?? demoStreamSeed,
       counts = counts ?? demoStreamCounts,
       types = types ?? demoStreamTypes,
       items = items ?? demoPrivateStreamItems,
       now = now ?? DateTime.now;

  /// Puts the scripted sessions of [server] into the `data` of its `get_activity` reply.
  Future<void> apply(
    String server,
    String standIn,
    Map<String, dynamic> data,
    DemoSanitizer sanitizer,
    DemoFetch fetch,
  ) async {
    if (mode != 'overlay' && mode != 'replace') return;
    final sessions = await (_sessions[server] ??= _build(server, standIn, sanitizer, fetch).catchError((
      Object _,
    ) {
      _sessions.remove(server);
      return <_Session>[];
    }));
    final time = now();
    data['sessions'] = [
      if (mode == 'overlay') ...?(data['sessions'] as List?),
      for (final session in sessions) session.at(time),
    ];
    data['stream_count'] = '${(data['sessions'] as List).length}';
  }

  /// Ends a scripted session of [server] named by a `terminate_session` request. False when the
  /// request is for a real session.
  Future<bool> terminate(String server, Map<String, String> params) async {
    final sessions = await _sessions[server];
    if (sessions == null) return false;
    final before = sessions.length;
    sessions.removeWhere(
      (session) =>
          session.json['session_id'] == params['session_id'] || session.json['session_key'] == params['session_key'],
    );
    return sessions.length < before;
  }

  Future<List<_Session>> _build(String server, String standIn, DemoSanitizer sanitizer, DemoFetch fetch) async {
    final random = seed == 0 ? Random() : Random(seed + standIn.codeUnits.fold<int>(0, (sum, unit) => sum + unit));
    final shuffled = [...pool.where((stream) => types.contains(stream.mediaType))]..shuffle(random);
    final shownTypes = <String>{};
    final firstOfEachType = [
      for (final way in shuffled)
        if (shownTypes.add(way.mediaType)) way,
    ];
    final ways = [...firstOfEachType, ...shuffled.where((way) => !firstOfEachType.contains(way))];
    final count = counts[standIn] ?? demoDefaultStreamCount;
    final script = [for (var i = 0; ways.isNotEmpty && i < count; i++) ways[i % ways.length]]..shuffle(random);
    final keys = items[standIn] ?? const [];
    if (script.isEmpty) return [];
    final chosen = [
      for (var i = 0; i < script.length; i++)
        i < keys.length && keys[i].isNotEmpty ? await _metadata(fetch, keys[i]) : null,
    ];
    final historyTypes = {for (var i = 0; i < script.length; i++) chosen[i]?['media_type'] ?? script[i].mediaType};

    final rows = <Map<String, dynamic>>[];
    for (final type in historyTypes) {
      final history = await fetch('get_history', {'media_type': type, 'length': '100'});
      rows.addAll([
        for (final row in (history is Map ? history['data'] as List? : null) ?? const [])
          if (row is Map<String, dynamic> && row['live'] != 1 && sanitizer.keeps(server, row)) row,
      ]);
    }
    rows.shuffle(random);

    final usedItems = {for (final item in chosen) ?item?['rating_key']?.toString()};
    final usedUsers = <Object?>{};
    final started = now();
    final sessions = <_Session>[];
    for (var i = 0; i < script.length; i++) {
      var item = chosen[i];
      final type = item?['media_type'] ?? script[i].mediaType;
      final matches = rows.where(
        (row) => row['media_type'] == type && (item != null || !usedItems.contains('${row['rating_key']}')),
      );
      final row =
          matches.where((row) => !usedUsers.contains(row['user_id'])).firstOrNull ??
          matches.firstOrNull ??
          (item != null ? rows.firstOrNull : null);
      if (row == null) continue;
      usedUsers.add(row['user_id']);
      if (item == null) {
        usedItems.add('${row['rating_key']}');
        item = await _metadata(fetch, '${row['rating_key']}');
        if (item == null) continue;
      }
      sessions.add(_Session(_json(sessions.length + 1, script[i], row, item), script[i], started));
    }
    return sessions;
  }

  /// The metadata of a movie, episode or track, or null for anything else.
  static Future<Map<String, dynamic>?> _metadata(DemoFetch fetch, String ratingKey) async {
    final metadata = await fetch('get_metadata', {'rating_key': ratingKey});
    if (metadata is Map<String, dynamic> && const {'movie', 'episode', 'track'}.contains(metadata['media_type'])) {
      return metadata;
    }
    debugPrint('DEMO_DATA: $ratingKey is not the rating key of a movie, episode or track');
    return null;
  }

  static Map<String, dynamic> _json(int index, DemoStream stream, Map<String, dynamic> row, Map<String, dynamic> item) {
    final media = (item['media_info'] as List?)?.whereType<Map<String, dynamic>>().firstOrNull ?? const {};
    final tracks = [
      for (final part in (media['parts'] as List?)?.whereType<Map<String, dynamic>>() ?? const <Map<String, dynamic>>[])
        ...(part['streams'] as List?)?.whereType<Map<String, dynamic>>() ?? const <Map<String, dynamic>>[],
    ];
    Map<String, dynamic> track(String type) =>
        tracks.firstWhere((track) => '${track['type']}' == type, orElse: () => const {});
    final videoTrack = track('1');
    final audioTrack = track('2');
    final subtitleTrack = track('3');

    final video = item['media_type'] != 'track';
    final transcode = stream.decision == 'transcode';
    final direct = stream.decision == 'direct play';
    final bitrate = transcode ? stream.bitrate : int.tryParse('${media['bitrate']}') ?? stream.bitrate;
    final mediaDecision = transcode ? 'transcode' : (direct ? 'direct play' : 'copy');

    return {
      for (final key in const [
        'rating_key',
        'parent_rating_key',
        'grandparent_rating_key',
        'title',
        'parent_title',
        'grandparent_title',
        'media_index',
        'parent_media_index',
        'year',
        'thumb',
        'parent_thumb',
        'grandparent_thumb',
        'originally_available_at',
        'duration',
        'media_type',
        'section_id',
        'library_name',
      ])
        key: item[key],
      for (final key in const [
        'container',
        'video_codec',
        'video_full_resolution',
        'height',
        'width',
        'audio_codec',
        'audio_channel_layout',
      ])
        key: media[key] ?? '',
      'session_id': 'demo-$index',
      'session_key': '${900000 + index}',
      'state': stream.state,
      'user_id': row['user_id'],
      'friendly_name': row['friendly_name'],
      'user_thumb': '',
      'ip_address': stream.lan ? '192.168.1.${100 + index}' : '198.51.100.${10 + index}',
      'location': stream.lan ? 'lan' : 'wan',
      'local': stream.lan ? 1 : 0,
      'relay': 0,
      'secure': 1,
      'live': 0,
      'platform': stream.platform,
      'platform_name': stream.platformName,
      'product': stream.product,
      'player': stream.product,
      'quality_profile': !transcode
          ? 'Original'
          : video
          ? '${_mbps(stream.bitrate)} Mbps ${stream.resolution}'
          : '${stream.bitrate} kbps',
      'bandwidth': '$bitrate',
      'stream_bitrate': '$bitrate',
      'stream_duration': item['duration'],
      'video_dynamic_range': video ? videoTrack['video_dynamic_range'] ?? 'SDR' : '',
      'audio_language': audioTrack['audio_language'] ?? '',
      'subtitles': stream.subtitles ? 1 : 0,
      'subtitle_codec': stream.subtitles ? subtitleTrack['subtitle_codec'] ?? 'srt' : '',
      'subtitle_language': stream.subtitles ? subtitleTrack['subtitle_language'] ?? 'English' : '',
      'stream_subtitle_codec': stream.subtitles ? (transcode ? '' : subtitleTrack['subtitle_codec'] ?? 'srt') : '',
      'stream_subtitle_decision': stream.subtitles ? (transcode ? 'burn' : 'copy') : '',
      'transcode_decision': stream.decision,
      'video_decision': video ? mediaDecision : '',
      'audio_decision': mediaDecision,
      'container_decision': direct ? 'direct play' : 'transcode',
      'stream_video_decision': video ? mediaDecision : '',
      'stream_audio_decision': mediaDecision,
      'stream_container_decision': direct ? 'direct play' : 'transcode',
      'stream_container': direct ? media['container'] ?? '' : 'mpegts',
      'stream_video_codec': video ? (transcode ? 'h264' : media['video_codec'] ?? '') : '',
      'stream_video_full_resolution': video
          ? (transcode ? stream.resolution : media['video_full_resolution'] ?? '')
          : '',
      'stream_video_dynamic_range': video ? (transcode ? 'SDR' : videoTrack['video_dynamic_range'] ?? 'SDR') : '',
      'stream_audio_codec': transcode ? 'aac' : media['audio_codec'] ?? '',
      'stream_audio_channel_layout': transcode ? 'stereo' : media['audio_channel_layout'] ?? '',
      'transcode_hw_decoding': transcode && stream.hardware ? 1 : 0,
      'transcode_hw_encoding': transcode && stream.hardware ? 1 : 0,
      'transcode_speed': transcode && stream.state == 'playing' ? '2.4' : '',
      'transcode_throttled': 0,
      'throttled': 0,
      'optimized_version': 0,
    };
  }
}

/// Megabits the way Plex writes them in quality names: 4, 1.5.
String _mbps(int kbps) => kbps % 1000 == 0 ? '${kbps ~/ 1000}' : '${kbps / 1000}';

class _Session {
  final Map<String, dynamic> json;
  final DemoStream stream;
  final DateTime started;

  _Session(this.json, this.stream, this.started);

  /// The session as the server would report it at [time].
  Map<String, dynamic> at(DateTime time) {
    final duration = int.tryParse('${json['duration']}') ?? 0;
    if (duration <= 0) return {...json};
    final elapsed = stream.state == 'playing' ? time.difference(started).inMilliseconds : 0;
    final offset = ((stream.start * duration).round() + elapsed) % duration;
    final progress = offset * 100 ~/ duration;
    return {
      ...json,
      'view_offset': '$offset',
      'progress_percent': '$progress',
      if (stream.decision == 'transcode') 'transcode_progress': '${min(100, progress + 12)}',
    };
  }
}
