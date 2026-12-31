import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/helpers/playback_estimate_helper.dart';

const _refresh = Duration(seconds: 5);

Duration _ms(int milliseconds) => Duration(milliseconds: milliseconds);

/// An estimate started from 60000 and counted 5 ticks, to 67500.
PlaybackEstimate _counted() => PlaybackEstimate(60000, _refresh, Duration.zero)..count(5);

void main() {
  test('starts half a refresh past the report, at most 5 seconds, counted from the last tick', () {
    expect(PlaybackEstimate(60000, _refresh, Duration.zero).position, 62500);
    expect(PlaybackEstimate(60000, const Duration(seconds: 30), Duration.zero).position, 65000);
    expect(PlaybackEstimate(60000, _refresh, _ms(400)).position, 62100);
  });

  test('moves a second each tick', () {
    expect(_counted().position, 67500);
    expect((_counted()..count(2)).position, 69500);
  });

  test('keeps counting when a report fits: repeated, trailing, or up to a second ahead', () {
    final estimate = _counted();
    estimate.report(60000, _refresh, Duration.zero);
    estimate.report(62000, _refresh, Duration.zero);
    estimate.report(68400, _refresh, _ms(100));
    estimate.report(59000, _refresh, Duration.zero);
    expect(estimate.position, 67500);
  });

  test('starts over from a report more than a second ahead, as after a seek forward', () {
    expect((_counted()..report(68501, _refresh, Duration.zero)).position, 71001);
    expect((_counted()..report(80000, _refresh, _ms(300))).position, 82200);
  });

  test('starts over from a report further behind than a refresh allows, as after a seek back or a pause', () {
    expect((_counted()..report(58999, _refresh, Duration.zero)).position, 61499);
    expect((_counted()..report(10000, _refresh, _ms(300))).position, 12200);
  });

  test('with a long refresh, allows for a report as old as the report interval', () {
    const refresh = Duration(seconds: 20);
    PlaybackEstimate counted() => PlaybackEstimate(60000, refresh, Duration.zero)..count(20);

    expect((counted()..report(69500, refresh, Duration.zero)).position, 85000);
    expect((counted()..report(68000, refresh, Duration.zero)).position, 73000);
  });
}
