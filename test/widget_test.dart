import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_mate/core/theme/app_theme.dart';
import 'package:expense_mate/core/widgets/app_button.dart';
import 'package:expense_mate/core/widgets/app_empty_state.dart';
import 'package:expense_mate/core/widgets/budget_progress_bar.dart';
import 'package:expense_mate/core/widgets/transaction_tile.dart';

void main() {
  group('Design System Widget Tests', () {
    testWidgets('AppButton renders properly and triggers callback', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AppButton(
              label: 'Save expense',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Save expense'), findsOneWidget);
      await tester.tap(find.text('Save expense'));
      expect(tapped, isTrue);
    });

    testWidgets('AppButton loading state disables interaction and shows spinner', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AppButton(
              label: 'Save expense',
              isLoading: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Save expense'), findsNothing);
    });

    testWidgets('BudgetProgressBar renders spent/limit and status correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: BudgetProgressBar(
              title: 'Groceries',
              spentAmount: 85.0,
              budgetLimit: 100.0,
              currency: 'USD',
            ),
          ),
        ),
      );

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('\$85.00 / \$100.00'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.textContaining('left (approaching limit)'), findsOneWidget);
    });

    testWidgets('TransactionTile renders income with positive sign and color', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: TransactionTile(
              title: 'Client Payment',
              categoryName: 'Freelance',
              amount: 1500.0,
              type: 'income',
              occurredAt: DateTime(2026, 11, 1),
              currency: 'USD',
            ),
          ),
        ),
      );

      expect(find.text('Client Payment'), findsOneWidget);
      expect(find.text('+\$1,500.00'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
    });

    testWidgets('AppEmptyState displays icon, title, message and action', (tester) async {
      bool actionTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AppEmptyState(
              title: 'No transactions found',
              message: 'Add an expense to start tracking.',
              actionLabel: 'Add transaction',
              onAction: () => actionTriggered = true,
            ),
          ),
        ),
      );

      expect(find.text('No transactions found'), findsOneWidget);
      expect(find.text('Add an expense to start tracking.'), findsOneWidget);
      expect(find.text('Add transaction'), findsOneWidget);

      await tester.tap(find.text('Add transaction'));
      expect(actionTriggered, isTrue);
    });
  });
}
