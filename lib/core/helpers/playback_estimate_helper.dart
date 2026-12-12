import 'dart:math';

/// Estimates where a playing session is between refreshes, in milliseconds.
///
/// Each refresh passes in the position Plex reported with [report], and [positionAt] gives the position to show at
/// any moment.
class PlaybackEstimate {
  /// How often players report their position to Plex while playing.
  static const _reportInterval = 10000;

  /// Time allowed for a refresh request to reach Tautulli and come back.
  static const _requestAllowance = 1000;

  /// How old a report probably is when the app first sees it: half the refresh rate, at most half the report
  /// interval.
  final int _likelyReportAge;

  /// The newest reported position, and when the app first saw it. Together they give the target: where that report
  /// puts playback now.
  int _reported;
  DateTime _seenAt;

  /// The position last worked out, without [_likelyReportAge], and when. It only differs from the target while it
  /// slows down to let a report that trails it catch up.
  int _position;
  DateTime _positionAt;

  PlaybackEstimate(int reported, DateTime now, Duration refreshRate)
    : _likelyReportAge = min(refreshRate.inMilliseconds, _reportInterval) ~/ 2,
      _reported = reported,
      _seenAt = now,
      _position = reported,
      _positionAt = now;

  void report(int reported, DateTime now, Duration sinceLastRefresh) {
    // Plex repeats the last report until the player reports again; starting the count over would set it back.
    if (reported == _reported) return;

    // Count up to now against the previous report before switching to the new one.
    _advance(now);
    _reported = reported;
    _seenAt = now;

    // A report can be at most this old. Further behind than that, playback went back (a seek or a pause), so step
    // back to the report. Otherwise keep the position and let _advance slow it down.
    final maxAge = min(sinceLastRefresh.inMilliseconds, _reportInterval) + _requestAllowance;
    if (_position > reported + maxAge) _position = reported;
  }

  int positionAt(DateTime now) => _advance(now) + _likelyReportAge;

  /// Moves the position forward to [now]: straight to the target when at or behind it, otherwise at three-quarter
  /// speed but never below the target. The position never goes down here.
  int _advance(DateTime now) {
    final elapsed = now.difference(_positionAt).inMilliseconds;
    final target = _reported + now.difference(_seenAt).inMilliseconds;
    _position = _position + elapsed <= target ? target : max(target, _position + elapsed * 3 ~/ 4);
    _positionAt = now;
    return _position;
  }
}
