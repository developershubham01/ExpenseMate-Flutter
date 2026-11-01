import 'package:intl/intl.dart';

/// Formatter for dates, times, and financial periods
class DateFormatter {
  const DateFormatter._();

  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _dayOfWeekShort = DateFormat('EEE, MMM d');

  /// Formats date for display in transaction tiles or detail pages
  static String formatDate(DateTime dateTime) {
    return _shortDate.format(dateTime.toLocal());
  }

  /// Formats time
  static String formatTime(DateTime dateTime) {
    return _time.format(dateTime.toLocal());
  }

  /// Formats month and year, e.g. "November 2026"
  static String formatMonthYear(DateTime dateTime) {
    return _monthYear.format(dateTime.toLocal());
  }

  /// Human-friendly relative date header ("Today", "Yesterday", or "Oct 24, 2026")
  static String formatRelativeHeader(DateTime dateTime) {
    final local = dateTime.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(local.year, local.month, local.day);

    final difference = today.difference(itemDate).inDays;
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else {
      return _dayOfWeekShort.format(local);
    }
  }

  /// Formats a period range, e.g., "Nov 1 – Nov 30, 2026"
  static String formatPeriodRange(DateTime start, DateTime end) {
    return '${_shortDate.format(start.toLocal())} – ${_shortDate.format(end.toLocal())}';
  }
}

