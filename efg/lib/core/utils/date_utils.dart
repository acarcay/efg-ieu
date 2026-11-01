import 'package:intl/intl.dart';

/// Turkish date helpers used across the app (e.g. "3 Ekim 2024", "3 Eki").
abstract final class DateUtilsX {
  static const String locale = 'tr_TR';

  static String fullDate(DateTime date) => DateFormat('d MMMM y', locale).format(date);

  static String shortDate(DateTime date) => DateFormat('d MMM', locale).format(date);

  static String time(DateTime date) => DateFormat('HH:mm', locale).format(date);

  /// "Bugün", "Yarın" or a short date.
  static String relativeDay(DateTime date, {DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    final diff = _dateOnly(date).difference(today).inDays;
    return switch (diff) {
      0 => 'Bugün',
      1 => 'Yarın',
      -1 => 'Dün',
      _ => shortDate(date),
    };
  }

  /// "Günaydın" / "İyi günler" / "İyi akşamlar" based on the hour.
  static String greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) return 'Günaydın';
    if (hour < 18) return 'İyi günler';
    return 'İyi akşamlar';
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}

