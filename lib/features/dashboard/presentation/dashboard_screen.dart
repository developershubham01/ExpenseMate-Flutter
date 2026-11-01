import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/formatting/date_formatter.dart';
import '../../../core/formatting/money_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_skeleton.dart';
import '../../../core/widgets/budget_progress_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../budgets/presentation/budgets_controller.dart';
import '../../transactions/data/transactions_repository.dart';
import '../../transactions/presentation/transactions_controller.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  ({DateTime start, DateTime end}) get _currentMonthBounds {
    final start = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final end = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0, 23, 59, 59);
    return (start: start, end: end);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final user = ref.watch(authControllerProvider).value;
    final currency = user?.preferredCurrency ?? 'USD';
    final bounds = _currentMonthBounds;

    final totalsAsync = ref.watch(financialTotalsProvider(bounds));
    final recentTxAsync = ref.watch(
      transactionsListProvider(
        TransactionFilterParams(
          startDate: bounds.start,
          endDate: bounds.end,
          limit: 5,
        ),
      ),
    );
    final budgetProgressAsync = ref.watch(budgetProgressListProvider);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: colors.canvas,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user?.displayName.isNotEmpty == true ? user!.displayName : "there"}',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            Text(
              DateFormatter.formatMonthYear(_selectedMonth),
              style: textTheme.labelSmall?.copyWith(
                color: colors.inkMuted,
              ),
            ),
          ],
        ),
        actions: [
          // Period navigation
          AppIconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            semanticLabel: 'Previous month',
            onPressed: _previousMonth,
          ),
          AppIconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            semanticLabel: 'Next month',
            onPressed: _nextMonth,
          ),
          // Profile/Settings shortcut
          AppIconButton(
            icon: CircleAvatar(
              radius: 14,
              backgroundColor: colors.accentSoft,
              child: Text(
                user?.displayName.isNotEmpty == true
                    ? user!.displayName.substring(0, 1).toUpperCase()
                    : 'U',
                style: TextStyle(
                  color: colors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            semanticLabel: 'Settings',
            onPressed: () => context.push('/settings'),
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
          ref.invalidate(budgetProgressListProvider);
        },
        child: ResponsiveContainer(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 640;

              final balanceWidget = totalsAsync.when(
                data: (totals) => _BalanceCard(
                  totals: totals,
                  currency: currency,
                  periodName: DateFormatter.formatMonthYear(_selectedMonth),
                ),
                loading: () => const AppLoadingSkeleton(height: 140),
                error: (err, _) => AppErrorView(
                  message: 'Failed to load balance summary',
                  onRetry: () => ref.refresh(financialTotalsProvider(bounds)),
                ),
              );

              final miniCardsWidget = totalsAsync.when(
                data: (totals) => Row(
                  children: [
                    Expanded(
                      child: _IncomeExpenseMiniCard(
                        title: 'Income',
                        amount: totals.totalIncome,
                        type: 'income',
                        currency: currency,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _IncomeExpenseMiniCard(
                        title: 'Expense',
                        amount: totals.totalExpense,
                        type: 'expense',
                        currency: currency,
                      ),
                    ),
                  ],
                ),
                loading: () => const Row(
                  children: [
                    Expanded(child: AppLoadingSkeleton(height: 80)),
                    SizedBox(width: 12),
                    Expanded(child: AppLoadingSkeleton(height: 80)),
                  ],
                ),
                error: (error, stack) => const SizedBox.shrink(),
              );

              final trendWidget = recentTxAsync.when(
                data: (txList) {
                  if (txList.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Spending Trend',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SpendingTrendChart(transactions: txList, currency: currency),
                      const SizedBox(height: 24),
                    ],
                  );
                },
                loading: () => const AppLoadingSkeleton(height: 180),
                error: (error, stack) => const SizedBox.shrink(),
              );

              final budgetWidget = budgetProgressAsync.when(
                data: (budgets) {
                  if (budgets.isEmpty) return const SizedBox.shrink();
                  final first = budgets.first;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Budget Status',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.ink,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => context.go('/budgets'),
                            child: Text(
                              'View all',
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppCard(
                        child: BudgetProgressBar(
                          title: first.budget.isOverall
                              ? 'Monthly Overall Budget'
                              : (first.budget.categoryName ?? 'Category Budget'),
                          spentAmount: first.spentAmount,
                          budgetLimit: first.limit,
                          currency: first.budget.currency,
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
                loading: () => const AppLoadingSkeleton(height: 90),
                error: (error, stack) => const SizedBox.shrink(),
              );

              final recentTxWidget = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/transactions'),
                        child: Text(
                          'See all',
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  recentTxAsync.when(
                    data: (txList) {
                      if (txList.isEmpty) {
                        return AppEmptyState(
                          title: 'No transactions yet',
                          message: 'Record your first expense or income to track your cash flow.',
                          actionLabel: 'Add transaction',
                          onAction: () => context.push('/transactions/add'),
                        );
                      }
                      return AppCard(
                        padding: EdgeInsets.zero,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: txList.length,
                          separatorBuilder: (context, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final tx = txList[index];
                            return TransactionTile(
                              title: tx.description.isNotEmpty ? tx.description : (tx.merchant ?? 'Transaction'),
                              categoryName: tx.categoryName ?? 'Other',
                              categoryIconKey: tx.categoryIconKey,
                              categoryColorHex: tx.categoryColorHex,
                              amount: tx.amount,
                              type: tx.type,
                              occurredAt: tx.occurredAt,
                              currency: tx.currency,
                              accountName: tx.accountName,
                              onTap: () => context.push('/transactions/${tx.id}'),
                            );
                          },
                        ),
                      );
                    },
                    loading: () => const SkeletonList(itemCount: 3, itemHeight: 68),
                    error: (err, _) => AppErrorView(
                      message: 'Failed to load recent transactions',
                      onRetry: () => ref.invalidate(transactionsListProvider),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              );

              if (isWide) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Balances & Trends
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            balanceWidget,
                            const SizedBox(height: 16),
                            miniCardsWidget,
                            const SizedBox(height: 24),
                            trendWidget,
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      // Right Column: Budgets & Recent Transactions
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            budgetWidget,
                            recentTxWidget,
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              // Mobile Layout (Compact Single Column)
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    balanceWidget,
                    const SizedBox(height: 16),
                    miniCardsWidget,
                    const SizedBox(height: 24),
                    trendWidget,
                    budgetWidget,
                    recentTxWidget,
                  ],
                ),
              );
            },
          ),
        ),
    ),
  );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.totals,
    required this.currency,
    required this.periodName,
  });

  final FinancialTotals totals;
  final String currency;
  final String periodName;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final balanceFormatted = MoneyFormatter.format(totals.netBalance, currency: currency);

    return AppCard(
      color: colors.surfaceRaised,
      borderColor: colors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Net Cash Flow',
                style: textTheme.labelMedium?.copyWith(
                  color: colors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  periodName,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              balanceFormatted,
              style: AppTypography.tabularFigures(
                textTheme.displayLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Calculated from total income minus expenses for this period. Transfers are excluded.',
            style: textTheme.labelSmall?.copyWith(
              color: colors.inkMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomeExpenseMiniCard extends StatelessWidget {
  const _IncomeExpenseMiniCard({
    required this.title,
    required this.amount,
    required this.type,
    required this.currency,
  });

  final String title;
  final double amount;
  final String type;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final isIncome = type == 'income';
    final amountColor = isIncome ? colors.positive : colors.negative;
    final icon = isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded;
    final iconBg = isIncome ? colors.positiveSoft : colors.negativeSoft;

    final formatted = MoneyFormatter.format(amount, currency: currency);

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: amountColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelSmall?.copyWith(color: colors.inkMuted),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatted,
                    style: AppTypography.tabularFigures(
                      textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.ink,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendingTrendChart extends StatelessWidget {
  const _SpendingTrendChart({
    required this.transactions,
    required this.currency,
  });

  final List<dynamic> transactions;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    // Aggregate expenses by day
    final Map<int, double> dailyExpenses = {};
    for (final tx in transactions) {
      if (tx.type == 'expense') {
        final day = tx.occurredAt.day as int;
        dailyExpenses[day] = (dailyExpenses[day] ?? 0.0) + (tx.amount as double);
      }
    }

    final days = dailyExpenses.keys.toList()..sort();
    if (days.isEmpty) {
      return const SizedBox.shrink();
    }

    final spots = <FlSpot>[];
    for (int i = 0; i < days.length; i++) {
      spots.add(FlSpot(i.toDouble(), dailyExpenses[days[i]]!));
    }

    if (spots.length == 1) {
      spots.insert(0, FlSpot(-1, 0));
    }

    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final topLimit = maxY <= 0 ? 100.0 : maxY * 1.25;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: SizedBox(
        height: 160,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: topLimit,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: topLimit / 4 > 0 ? topLimit / 4 : 25,
              getDrawingHorizontalLine: (value) => FlLine(
                color: colors.border.withValues(alpha: 0.5),
                strokeWidth: 1,
              ),
            ),
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.25,
                color: colors.accent,
                barWidth: 2.5,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: colors.accent.withValues(alpha: 0.1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
