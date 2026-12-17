import 'dart:math';

/// Counts a playing session's position forward between refreshes, in milliseconds.
///
/// The count moves a second at each tick. A refresh passes in the position Plex reported with [report], which only
/// moves the count when playback can't be where the count is, as after a seek, or a pause or buffering that ended
/// between refreshes. Each call takes the time since the last tick, so the count stays in step with the ticks.
class PlaybackEstimate {
  /// How often players report their position to Plex while playing.
  static const _reportInterval = 10000;

  /// Time allowed for a refresh request to reach Tautulli and come back.
  static const _requestAllowance = 1000;

  /// How old a report probably is when the app first sees it: half the refresh rate, at most half the report
  /// interval. The count starts this far past a report, so it can be this far ahead of playback.
  final int _likelyReportAge;

  int _reported;

  /// The position at the last tick.
  late int _position;

  PlaybackEstimate(this._reported, Duration refreshRate, Duration sinceTick)
    : _likelyReportAge = min(refreshRate.inMilliseconds, _reportInterval) ~/ 2 {
    _startFrom(_reported, sinceTick);
  }

  /// The position at the last tick, which is the position shown until the next.
  int get position => _position;

  void count(int ticks) => _position += ticks * 1000;

  void report(int reported, Duration sinceLastRefresh, Duration sinceTick) {
    // Plex repeats the last report until the player reports again.
    if (reported == _reported) return;
    _reported = reported;

    // The report is newer than the last refresh, so playback is now between it and its greatest possible age past it.
    // Up to a second behind it is left alone, so that later reports, each a little fresher, don't nudge the count.
    final maxAge = min(sinceLastRefresh.inMilliseconds, _reportInterval) + _requestAllowance;
    final position = _position + sinceTick.inMilliseconds;

    if (position + 1000 < reported || position > reported + maxAge + _likelyReportAge) _startFrom(reported, sinceTick);
  }

  void _startFrom(int reported, Duration sinceTick) =>
      _position = reported + _likelyReportAge - sinceTick.inMilliseconds;
}
