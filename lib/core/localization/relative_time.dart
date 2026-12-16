import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'app_locales.dart';

/// Short, scannable time labels: "Just now", "2 h ago", "Yesterday",
/// "Mon", "12 Jan". Numbers use Bangla digits in Bangla.
String formatRelativeTime(DateTime time, DateTime now, Locale locale) {
  final diff = now.difference(time);
  final tag = locale.toLanguageTag();

  if (diff.inMinutes < 1) return 'time.justNow'.tr();
  if (diff.inMinutes < 60) {
    return 'time.minutesAgo'.tr(
      args: [localizeDigits('${diff.inMinutes}', locale)],
    );
  }

  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(time.year, time.month, time.day);
  final daysAgo = today.difference(day).inDays;

  if (daysAgo == 0) {
    return 'time.hoursAgo'.tr(
      args: [localizeDigits('${diff.inHours}', locale)],
    );
  }
  if (daysAgo == 1) return 'time.yesterday'.tr();
  if (daysAgo < 7) {
    return localizeDigits(DateFormat.E(tag).format(time), locale);
  }
  return localizeDigits(DateFormat.MMMd(tag).format(time), locale);
}

const _banglaDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

String localizeDigits(String input, Locale locale) {
  if (!AppLocales.isBangla(locale)) return input;
  final buffer = StringBuffer();
  for (final unit in input.runes) {
    final digit = unit - 0x30;
    if (digit >= 0 && digit <= 9) {
      buffer.write(_banglaDigits[digit]);
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}
