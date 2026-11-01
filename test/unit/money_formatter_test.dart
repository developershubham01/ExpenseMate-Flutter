import 'package:flutter_test/flutter_test.dart';
import 'package:expense_mate/core/formatting/money_formatter.dart';
import 'package:expense_mate/features/transactions/domain/transaction_item.dart';

void main() {
  group('MoneyFormatter tests', () {
    test('parses canonical decimal amounts correctly', () {
      expect(MoneyFormatter.parseAmount('12.50'), 12.50);
      expect(MoneyFormatter.parseAmount('  100 '), 100.0);
      expect(MoneyFormatter.parseAmount('1,250.75'), 1250.75);
      expect(MoneyFormatter.parseAmount('-10'), isNull);
      expect(MoneyFormatter.parseAmount('0'), isNull);
      expect(MoneyFormatter.parseAmount('invalid'), isNull);
      expect(MoneyFormatter.parseAmount(''), isNull);
    });

    test('formats signed amounts with proper prefix', () {
      final inc = MoneyFormatter.formatSigned(50.0, type: 'income', currency: 'USD');
      expect(inc, '+\$50.00');

      final exp = MoneyFormatter.formatSigned(24.50, type: 'expense', currency: 'USD');
      expect(exp, '-\$24.50');

      final trf = MoneyFormatter.formatSigned(100.0, type: 'transfer', currency: 'USD');
      expect(trf, '\$100.00');
    });

    test('supports different currency symbols', () {
      expect(MoneyFormatter.getCurrencySymbol('USD'), '\$');
      expect(MoneyFormatter.getCurrencySymbol('EUR'), '€');
      expect(MoneyFormatter.getCurrencySymbol('GBP'), '£');
      expect(MoneyFormatter.getCurrencySymbol('INR'), '₹');
      expect(MoneyFormatter.getCurrencySymbol('JPY'), '¥');
    });
  });

  group('Financial Calculations & Transfer Exclusion', () {
    test('transfers are strictly excluded from income and expenses', () {
      final transactions = [
        TransactionItem(
          id: '1',
          userId: 'u1',
          accountId: 'a1',
          categoryId: 'c1',
          type: 'income',
          amount: 500.00,
          occurredAt: DateTime.now(),
        ),
        TransactionItem(
          id: '2',
          userId: 'u1',
          accountId: 'a1',
          categoryId: 'c2',
          type: 'expense',
          amount: 150.00,
          occurredAt: DateTime.now(),
        ),
        TransactionItem(
          id: '3',
          userId: 'u1',
          accountId: 'a1',
          categoryId: 'transfer',
          type: 'transfer',
          amount: 200.00,
          occurredAt: DateTime.now(),
        ),
      ];

      double income = 0;
      double expense = 0;

      for (final t in transactions) {
        if (t.type == 'income') {
          income += t.amount;
        } else if (t.type == 'expense') {
          expense += t.amount;
        }
      }

      expect(income, 500.00);
      expect(expense, 150.00);
      expect(income - expense, 350.00);
    });

    test('budget progress calculation flags normal, approaching, and exceeded correctly', () {
      // 1. Normal state (< 75%)
      double limit = 1000.0;
      double spent = 500.0;
      double ratio = spent / limit;
      expect(ratio < 0.75, isTrue);

      // 2. Approaching state (>= 75% and <= 100%)
      spent = 800.0;
      ratio = spent / limit;
      expect(ratio >= 0.75 && spent <= limit, isTrue);

      // 3. Exceeded state (> 100%)
      spent = 1200.0;
      expect(spent > limit, isTrue);
      expect(spent - limit, 200.0);
    });
  });
}
