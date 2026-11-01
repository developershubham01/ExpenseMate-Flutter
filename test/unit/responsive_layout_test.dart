import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_mate/core/theme/app_theme.dart';
import 'package:expense_mate/core/widgets/app_button.dart';
import 'package:expense_mate/core/widgets/budget_progress_bar.dart';
import 'package:expense_mate/core/widgets/responsive_container.dart';
import 'package:expense_mate/core/widgets/transaction_tile.dart';

void main() {
  group('Responsiveness Tests across Screen Dimensions', () {
    testWidgets('BudgetProgressBar renders without overflow at 320dp (compact)', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: BudgetProgressBar(
                    title: 'Ultra Long Category Budget Name That Could Wrap',
                    spentAmount: 99999.50,
                    budgetLimit: 100000.00,
                    currency: 'USD',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('TransactionTile renders without overflow at 320dp with large amounts', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: 320,
              child: TransactionTile(
                title: 'High Volume Multi-Word Transaction Merchant Title',
                categoryName: 'Business Operations',
                amount: 987654.32,
                type: 'income',
                occurredAt: DateTime(2026, 11, 1),
                currency: 'USD',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('+\$987,654.32'), findsOneWidget);
    });

    testWidgets('ResponsiveContainer constrains max width on tablet width (1024dp)', (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const double containerMaxWidth = 840.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: ResponsiveContainer(
              maxWidth: containerMaxWidth,
              child: SizedBox(
                width: double.infinity,
                height: 100,
                key: Key('inner_box'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final innerBox = tester.getRect(find.byKey(const Key('inner_box')));
      expect(innerBox.width, containerMaxWidth);
    });

    testWidgets('ResponsiveContainer expands to full width on mobile (360dp)', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: ResponsiveContainer(
              child: SizedBox(
                width: double.infinity,
                height: 100,
                key: Key('mobile_inner_box'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final innerBox = tester.getRect(find.byKey(const Key('mobile_inner_box')));
      expect(innerBox.width, 360.0);
    });

    testWidgets('AppButton scales down text without overflow on 320dp', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: 200,
              child: AppButton(
                label: 'Very Long Button Label Designed To Test Scaling Gracefully',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
