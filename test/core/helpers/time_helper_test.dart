import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/helpers/time_helper.dart';

void main() {
  test('simple shows hours and minutes, or seconds under a minute, in the given language', () {
    const en = Locale('en');
    expect(TimeHelper.simple(const Duration(seconds: 2), en), '2 seconds');
    expect(TimeHelper.simple(const Duration(seconds: 90), en), '1 minute');
    expect(TimeHelper.simple(const Duration(hours: 1), en), '1 hour');
    expect(TimeHelper.simple(const Duration(hours: 25, minutes: 6), en), '25 hours 6 minutes');
    expect(TimeHelper.simple(const Duration(seconds: 2), const Locale('fr')), '2 secondes');
    expect(TimeHelper.simple(const Duration(seconds: 2), const Locale('sq')), '2 seconds');
  });

  test('simple uses the word each language uses for zero', () {
    expect(TimeHelper.simple(Duration.zero, const Locale('en')), '0 seconds');
    expect(TimeHelper.simple(Duration.zero, const Locale('de')), '0 Sekunden');
    expect(TimeHelper.simple(Duration.zero, const Locale('fr')), '0 seconde');
    expect(TimeHelper.simple(Duration.zero, const Locale('ru')), '0 секунд');
  });
}
