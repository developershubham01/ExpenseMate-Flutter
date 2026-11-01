import 'package:flutter_test/flutter_test.dart';
import 'package:expense_mate/core/formatting/date_formatter.dart';
import 'package:expense_mate/core/formatting/money_formatter.dart';

void main() {
  group('Date boundary tests', () {
    test('month year formatting displays accurate month name and year', () {
      final date = DateTime(2026, 11, 1, 12, 0);
      expect(DateFormatter.formatMonthYear(date), 'November 2026');
    });

    test('relative date header recognizes Today and Yesterday', () {
      final now = DateTime.now();
      expect(DateFormatter.formatRelativeHeader(now), 'Today');

      final yesterday = now.subtract(const Duration(days: 1));
      expect(DateFormatter.formatRelativeHeader(yesterday), 'Yesterday');
    });

    test('period range formatting outputs clean start and end string', () {
      final start = DateTime(2026, 11, 1);
      final end = DateTime(2026, 11, 30);
      final range = DateFormatter.formatPeriodRange(start, end);
      expect(range, contains('Nov 1, 2026'));
      expect(range, contains('Nov 30, 2026'));
    });
  });

  group('Amount validation edge cases', () {
    test('rejects negative and zero amounts', () {
      expect(MoneyFormatter.parseAmount('0.00'), isNull);
      expect(MoneyFormatter.parseAmount('-15.00'), isNull);
      expect(MoneyFormatter.parseAmount('0'), isNull);
    });

    test('handles decimal precision up to 2 decimal places properly', () {
      expect(MoneyFormatter.parseAmount('19.999'), 20.0);
      expect(MoneyFormatter.parseAmount('19.99'), 19.99);
      expect(MoneyFormatter.parseAmount('19.9'), 19.90);
    });
  });
}

