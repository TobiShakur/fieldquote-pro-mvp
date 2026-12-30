import 'package:intl/intl.dart';

/// Relative date labels and clock-safe formatting helpers.
abstract final class DateFormatter {
  static final DateFormat _weekdayDate = DateFormat('EEEE, MMM d');
  static final DateFormat _shortDate = DateFormat('MMM d');
  static final DateFormat _fullDate = DateFormat('MMM d, yyyy');
  static final DateFormat _time24 = DateFormat('HH:mm');

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatHeaderDate(DateTime date) => _weekdayDate.format(date);

  static String formatShortDate(DateTime date) => _shortDate.format(date);

  static String formatFullDate(DateTime date) => _fullDate.format(date);

  static String formatTime24(DateTime date) => _time24.format(date);

  static String formatTimeRange(DateTime start, int durationMinutes) {
    final end = start.add(Duration(minutes: durationMinutes));
    return '${_time24.format(start)}–${_time24.format(end)}';
  }

  static String formatRelativeDay(DateTime target, DateTime reference) {
    final today = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(target.year, target.month, target.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return _shortDate.format(target);
  }

  static String formatRelativeAge(DateTime issuedAt, DateTime reference) {
    final today = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(issuedAt.year, issuedAt.month, issuedAt.day);
    final diff = today.difference(day).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return '1 day ago';
    return '$diff days ago';
  }
}
