import 'dart:ui' show Locale;

import 'package:duration/duration.dart';
import 'package:easy_localization/easy_localization.dart' show StringTranslateExtension;
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../translations/locale_keys.g.dart';
import 'translation_helper.dart';

class TimeHelper {
  static String cleanDateTime(
    DateTime dateTime, {
    String? dateFormat,
    String? timeFormat,
    bool dateOnly = false,
    bool timeOnly = false,
  }) {
    final String parsedDateFormat = dateFormat != null ? _parseDateFormat(dateFormat) : 'y-MM-dd';
    final String parsedTimeFormat = timeFormat != null ? _parseTimeFormat(timeFormat) : 'HH:mm';

    return DateFormat(
      '${!timeOnly ? parsedDateFormat : ""} ${!dateOnly ? parsedTimeFormat : ""}',
    ).format(dateTime).trim();
  }

  static Map<String, int> durationMap(Duration duration) {
    return {
      'day': duration.inDays,
      'hour': duration.inHours.remainder(24),
      'min': duration.inMinutes.remainder(60),
      'sec': duration.inSeconds.remainder(60),
    };
  }

  static String eta(
    Duration? duration,
    int? progressPercent,
    String? timeFormat,
  ) {
    Duration time = Duration(
      milliseconds: ((duration?.inMilliseconds ?? 0) * (1 - ((progressPercent ?? 0) / 100))).round(),
    );

    DateTime eta = DateTime.now().add(time);

    final String parsedTimeFormat = timeFormat != null ? _parseTimeFormat(timeFormat) : 'HH:mm';

    return DateFormat(parsedTimeFormat).format(eta);
  }

  /// Converts a [Duration] to a `hh:mm:ss` format.
  static String hourMinSec(Duration duration) {
    if (duration.inHours <= 0) {
      return '${duration.inMinutes.remainder(60).toString().padLeft(1, "0")}:${duration.inSeconds.remainder(60).toString().padLeft(2, "0")}';
    } else {
      return '${duration.inHours}:${duration.inMinutes.remainder(60).toString().padLeft(2, "0")}:${duration.inSeconds.remainder(60).toString().padLeft(2, "0")}';
    }
  }

  static String logDate(
    int timeSinceEpochInMilliseconds, {
    String? dateFormat,
  }) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timeSinceEpochInMilliseconds);

    final String parsedDateFormat = dateFormat != null ? _parseDateFormat(dateFormat) : 'y-MM-dd';

    return DateFormat(parsedDateFormat).format(dateTime).trim();
  }

  static String logTime(
    int timeSinceEpochInMilliseconds, {
    String? timeFormat,
  }) {
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timeSinceEpochInMilliseconds);

    final String parsedTimeFormat = timeFormat != null ? '${_parseTimeFormat(timeFormat)}:ss' : 'HH:mm:ss';

    return DateFormat(parsedTimeFormat).format(dateTime).trim();
  }

  static String relativeTime(DateTime? dateTime, [Locale? locale]) {
    if (dateTime == null) return LocaleKeys.unknown_title.tr();

    return timeago.format(dateTime, locale: TranslationHelper.timeagoLocale(locale));
  }

  /// Hours and minutes, or seconds under a minute, in [locale]'s words: `1 hour 6 minutes`.
  static String simple(Duration duration, Locale locale) {
    final words = TranslationHelper.durationLocale(locale);
    if (duration.inSeconds == 0) {
      final sameWordAs = Intl.pluralLogic(0, locale: locale.languageCode, one: 1, few: 2, many: 5, other: 5);
      return '0${words.defaultSpacer}${words.second(sameWordAs, false)}';
    }

    return prettyDuration(
      duration,
      tersity: duration.inMinutes < 1 ? DurationTersity.second : DurationTersity.minute,
      upperTersity: DurationTersity.hour,
      locale: words,
    );
  }

  /// Returns a cleaner version of [Duration].
  ///
  /// Example: `1h, 6m` or `10m, 5s`.
  static String timeLeft(Duration? duration, int? progressPercent, Locale locale) {
    Duration time = Duration(
      milliseconds: ((duration?.inMilliseconds ?? 0) * (1 - ((progressPercent ?? 0) / 100))).round(),
    );

    if (time.inMinutes < 1) {
      return prettyDuration(
        time,
        abbreviated: true,
        tersity: DurationTersity.second,
        locale: TranslationHelper.durationLocale(locale),
      );
    } else {
      return prettyDuration(
        time,
        abbreviated: true,
        tersity: DurationTersity.minute,
        locale: TranslationHelper.durationLocale(locale),
      );
    }
  }
}

String _parseDateFormat(String dateFormat) {
  return dateFormat
      .replaceAll('YYYY', 'y')
      .replaceAll('YY', 'yy')
      // .replaceAll('MMMM', 'MMMM')
      // .replaceAll('MMM', 'MMM')
      // .replaceAll('MM', 'MM')
      // .replaceAll('M', 'M')
      .replaceAll('Mo', 'M')
      .replaceAll('dddd', 'EEEE')
      .replaceAll('ddd', 'E')
      .replaceAll('dd', 'E')
      .replaceAll('do', 'E')
      .replaceAll('d', 'E')
      .replaceAll('DDDo', 'DD')
      .replaceAll('DDDD', 'DDD')
      .replaceAll('DDD', 'DD')
      .replaceAll('DD', 'dd')
      .replaceAll('Do', 'd')
      .replaceAll('D', 'd');
}

String _parseTimeFormat(String timeFormat) {
  return timeFormat
      // .replaceAll('HH', 'HH')
      // .replaceAll('H', 'H')
      // .replaceAll('hh', 'hh')
      // .replaceAll('h', 'h')
      // .replaceAll('mm', 'mm')
      // .replaceAll('m', 'm')
      // .replaceAll('ss', 'ss')
      // .replaceAll('s', 's')
      .replaceAll('a', 'a')
      .replaceAll('A', 'a')
      .replaceAll('ZZ', '')
      .replaceAll('Z', '')
      .replaceAll('X', '');
}
