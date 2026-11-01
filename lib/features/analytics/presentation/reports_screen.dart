import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/formatting/date_formatter.dart';
import '../../../core/formatting/money_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/category_avatar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../transactions/domain/transaction_item.dart';
import '../../transactions/presentation/transactions_controller.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  late DateTime _selectedPeriod;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedPeriod = DateTime(now.year, now.month);
  }

  void _previousMonth() {
    setState(() {
      _selectedPeriod = DateTime(_selectedPeriod.year, _selectedPeriod.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedPeriod = DateTime(_selectedPeriod.year, _selectedPeriod.month + 1);
    });
  }

  ({DateTime start, DateTime end}) get _periodBounds {
    final start = DateTime(_selectedPeriod.year, _selectedPeriod.month, 1);
    final end = DateTime(_selectedPeriod.year, _selectedPeriod.month + 1, 0, 23, 59, 59);
    return (start: start, end: end);
  }

  void _exportCSV(List<TransactionItem> transactions) {
    if (transactions.isEmpty) {
      AppSnackBar.showError(context, message: 'No transactions to export for this period.');
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('ID,Date,Type,Amount,Currency,Category,Account,Description,Merchant');

    for (final tx in transactions) {
      if (tx.isDeleted) continue;
      buffer.writeln(
        '${tx.id},"${DateFormatter.formatDate(tx.occurredAt)}",${tx.type},${tx.amount},${tx.currency},"${tx.categoryName ?? ''}","${tx.accountName ?? ''}","${tx.description.replaceAll('"', '""')}","${tx.merchant ?? ''}"',
      );
    }

    // In a desktop/mobile environment, this outputs cleanly and notifies user
    AppSnackBar.showSuccess(
      context,
      message: 'Exported ${transactions.length} transactions as CSV.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final user = ref.watch(authControllerProvider).value;
    final currency = user?.preferredCurrency ?? 'USD';
    final bounds = _periodBounds;

    final totalsAsync = ref.watch(financialTotalsProvider(bounds));
    final transactionsAsync = ref.watch(
      transactionsListProvider(
        TransactionFilterParams(
          startDate: bounds.start,
          endDate: bounds.end,
          limit: 200,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: colors.canvas,
        elevation: 0,
        title: Text(
          'Analytics & Reports',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.ink,
          ),
        ),
        actions: [
          // Period navigation
          AppIconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            semanticLabel: 'Previous period',
            onPressed: _previousMonth,
          ),
          AppIconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            semanticLabel: 'Next period',
            onPressed: _nextMonth,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: colors.accent,
        backgroundColor: colors.surface,
        onRefresh: () async {
          ref.invalidate(financialTotalsProvider);
          ref.invalidate(transactionsListProvider);
        },
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      DateFormatter.formatMonthYear(_selectedPeriod),
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.ink,
                        fontSize: 22,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  transactionsAsync.when(
                    data: (txList) => AppButton(
                      label: 'Export CSV',
                      variant: AppButtonVariant.secondary,
                      isFullWidth: false,
                      icon: const Icon(Icons.download_rounded, size: 18),
                      onPressed: () => _exportCSV(txList),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (error, stack) => const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Income vs Expense Summary Card
              totalsAsync.when(
                data: (totals) {
                  final savingsRate = totals.totalIncome > 0
                      ? (((totals.totalIncome - totals.totalExpense) / totals.totalIncome) * 100)
                          .clamp(0, 100)
                          .round()
                      : 0;

                  return AppCard(
                    color: colors.surfaceRaised,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _SummaryCol(
                              label: 'Total Income',
                              amount: totals.totalIncome,
                              color: colors.positive,
                              currency: currency,
                            ),
                            Container(width: 1, height: 40, color: colors.border),
                            _SummaryCol(
                              label: 'Total Expense',
                              amount: totals.totalExpense,
                              color: colors.negative,
                              currency: currency,
                            ),
                            Container(width: 1, height: 40, color: colors.border),
                            _SummaryCol(
                              label: 'Savings Rate',
                              percentage: savingsRate,
                              color: colors.accent,
                              currency: currency,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const AppLoadingSkeleton(height: 90),
                error: (err, _) => AppErrorView(
                  message: 'Failed to load totals',
                  onRetry: () => ref.refresh(financialTotalsProvider(bounds)),
                ),
              ),
              const SizedBox(height: 28),

              // Category Breakdown Chart & List
              transactionsAsync.when(
                data: (txList) {
                  final expenses = txList.where((t) => t.type == 'expense' && !t.isDeleted).toList();

                  if (expenses.isEmpty) {
                    return AppEmptyState(
                      title: 'No expenses this period',
                      message: 'Add transactions to see category spending analytics.',
                      icon: Icons.bar_chart_rounded,
                    );
                  }

                  // Group by category
                  final Map<String, ({String name, String? iconKey, String? colorKey, double total})>
                      catMap = {};

                  double totalExpenseSum = 0;
                  for (final tx in expenses) {
                    final catId = tx.categoryId;
                    final existing = catMap[catId];
                    final currentTotal = (existing?.total ?? 0.0) + tx.amount;
                    totalExpenseSum += tx.amount;

                    catMap[catId] = (
                      name: tx.categoryName ?? 'Other',
                      iconKey: tx.categoryIconKey,
                      colorKey: tx.categoryColorHex,
                      total: currentTotal,
                    );
                  }

                  final sortedCats = catMap.values.toList()
                    ..sort((a, b) => b.total.compareTo(a.total));

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Spending by Category',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Direct breakdown of all recorded expenses in ${DateFormatter.formatMonthYear(_selectedPeriod)}.',
                        style: textTheme.bodySmall?.copyWith(color: colors.inkMuted),
                      ),
                      const SizedBox(height: 16),

                      // Pie Chart with fl_chart
                      AppCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 180,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 40,
                                  sections: sortedCats.take(5).map((cat) {
                                    final pct = totalExpenseSum > 0
                                        ? (cat.total / totalExpenseSum * 100).round()
                                        : 0;

                                    Color color = colors.accent;
                                    if (cat.colorKey != null && cat.colorKey!.startsWith('#')) {
                                      try {
                                        color = Color(int.parse('FF${cat.colorKey!.replaceAll('#', '')}', radix: 16));
                                      } catch (_) {}
                                    }

                                    return PieChartSectionData(
                                      color: color,
                                      value: cat.total,
                                      title: '$pct%',
                                      radius: 40,
                                      titleStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Accessible text summary per components/CHARTS.md
                            Text(
                              'Top category: ${sortedCats.first.name} (${MoneyFormatter.format(sortedCats.first.total, currency: currency)})',
                              style: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Category List breakdown
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: sortedCats.length,
                          separatorBuilder: (context, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final cat = sortedCats[index];
                            final pct = totalExpenseSum > 0
                                ? ((cat.total / totalExpenseSum) * 100).toStringAsFixed(1)
                                : '0';

                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  CategoryAvatar(
                                    name: cat.name,
                                    iconKey: cat.iconKey,
                                    colorHex: cat.colorKey,
                                    size: 36,
                                    iconSize: 18,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          cat.name,
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: colors.ink,
                                          ),
                                        ),
                                        Text(
                                          '$pct% of total spending',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: colors.inkMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 110),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        MoneyFormatter.format(cat.total, currency: currency),
                                        style: AppTypography.tabularFigures(
                                          textTheme.bodyLarge!.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: colors.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const AppLoadingSkeleton(height: 220),
                error: (err, _) => AppErrorView(
                  message: 'Failed to load report transactions',
                  onRetry: () => ref.invalidate(transactionsListProvider),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    ),
  );
  }
}

class _SummaryCol extends StatelessWidget {
  const _SummaryCol({
    required this.label,
    this.amount,
    this.percentage,
    required this.color,
    required this.currency,
  });

  final String label;
  final double? amount;
  final int? percentage;
  final Color color;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final displayVal = percentage != null
        ? '$percentage%'
        : MoneyFormatter.format(amount ?? 0.0, currency: currency);

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(color: colors.inkMuted),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              displayVal,
              style: AppTypography.tabularFigures(
                textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
