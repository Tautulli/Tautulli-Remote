import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/helpers/playback_estimate_helper.dart';

final _start = DateTime(2026);

DateTime _at(int milliseconds) => _start.add(Duration(milliseconds: milliseconds));

const _refresh = Duration(seconds: 5);

void main() {
  test('shows each report as half a refresh old, at most 5 seconds', () {
    expect(PlaybackEstimate(60000, _at(0), _refresh).positionAt(_at(0)), 62500);
    expect(PlaybackEstimate(60000, _at(0), const Duration(seconds: 30)).positionAt(_at(0)), 65000);
  });

  test('counts on from when the newest report was first seen', () {
    final estimate = PlaybackEstimate(60000, _at(0), _refresh);
    expect(estimate.positionAt(_at(1000)), 63500);

    estimate.report(60000, _at(5000), _refresh);
    expect(estimate.positionAt(_at(5000)), 67500, reason: 'the same report again');

    estimate.report(72000, _at(10000), _refresh);
    expect(estimate.positionAt(_at(10000)), 74500, reason: 'a report ahead of the estimate');
  });

  test('runs a quarter slower instead of stepping back when a newer report trails it', () {
    final estimate = PlaybackEstimate(60000, _at(0), _refresh);
    estimate.report(62000, _at(5000), _refresh);

    expect(estimate.positionAt(_at(5000)), 67500);
    expect(estimate.positionAt(_at(10000)), 71250);
    expect(estimate.positionAt(_at(17000)), 76500);
    expect(estimate.positionAt(_at(18000)), 77500);
  });

  test('after a pause between refreshes, falls back in line', () {
    final estimate = PlaybackEstimate(60000, _at(0), _refresh);
    estimate.report(61000, _at(5000), _refresh);

    expect(estimate.positionAt(_at(5000)), 67500);
    expect(estimate.positionAt(_at(21000)), 79500);
    expect(estimate.positionAt(_at(22000)), 80500);
  });

  test('steps back when the report is further behind than a refresh allows', () {
    final estimate = PlaybackEstimate(60000, _at(0), _refresh);
    estimate.report(10000, _at(5000), _refresh);

    expect(estimate.positionAt(_at(5000)), 12500);
    expect(estimate.positionAt(_at(6000)), 13500);
  });

  test('with a long refresh, steps back when the report is further behind than the client reports', () {
    const refresh = Duration(seconds: 20);

    final trailing = PlaybackEstimate(60000, _at(0), refresh);
    trailing.report(69500, _at(20000), refresh);
    expect(trailing.positionAt(_at(20000)), 85000);

    final skippedBack = PlaybackEstimate(60000, _at(0), refresh);
    skippedBack.report(68000, _at(20000), refresh);
    expect(skippedBack.positionAt(_at(20000)), 73000);
  });
}
