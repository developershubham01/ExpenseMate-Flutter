import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/formatting/money_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/budget_progress_bar.dart';
import '../../../core/widgets/category_avatar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../categories/domain/category_item.dart';
import '../../categories/presentation/categories_controller.dart';
import '../domain/budget_item.dart';
import 'budgets_controller.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  void _openAddBudgetModal({BudgetItem? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _AddBudgetSheet(existing: existing),
    );
  }

  Future<void> _deleteBudget(BudgetItem budget) async {
    final title = budget.isOverall ? 'Overall Monthly Budget' : (budget.categoryName ?? 'Budget');
    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Delete Budget',
      message: 'Are you sure you want to delete the budget for "$title"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );

    if (confirmed && mounted) {
      try {
        await ref.read(budgetsControllerProvider.notifier).deleteBudget(budget.id);
        if (mounted) {
          AppSnackBar.showSuccess(context, message: 'Budget deleted');
        }
      } catch (e) {
        if (mounted) AppSnackBar.showError(context, message: e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final progressAsync = ref.watch(budgetProgressListProvider);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: colors.canvas,
        elevation: 0,
        title: Text(
          'Budgets',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.ink,
          ),
        ),
        actions: [
          AppIconButton(
            icon: const Icon(Icons.add_rounded),
            semanticLabel: 'Create budget',
            onPressed: () => _openAddBudgetModal(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: colors.accent,
        backgroundColor: colors.surface,
        onRefresh: () async => ref.refresh(budgetProgressListProvider),
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly Budgets',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Track limits to ensure you never overspend your targets.',
                style: textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
              ),
              const SizedBox(height: 20),

              progressAsync.when(
                data: (progressList) {
                  if (progressList.isEmpty) {
                    return AppEmptyState(
                      title: 'No budgets created',
                      message: 'Set an overall monthly limit or category targets to monitor your progress.',
                      actionLabel: 'Create budget',
                      onAction: () => _openAddBudgetModal(),
                    );
                  }

                  final overall = progressList.where((p) => p.budget.isOverall).toList();
                  final categoryBudgets = progressList.where((p) => !p.budget.isOverall).toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overall budget feature card
                      if (overall.isNotEmpty) ...[
                        Text(
                          'Overall Target',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...overall.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: AppCard(
                                color: colors.surfaceRaised,
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Overall Monthly Limit',
                                          style: textTheme.labelLarge?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: colors.ink,
                                          ),
                                        ),
                                        PopupMenuButton<String>(
                                          icon: Icon(Icons.more_vert, size: 20, color: colors.inkMuted),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          onSelected: (val) {
                                            if (val == 'edit') _openAddBudgetModal(existing: item.budget);
                                            if (val == 'delete') _deleteBudget(item.budget);
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(value: 'edit', child: Text('Edit')),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text('Delete', style: TextStyle(color: colors.negative)),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    BudgetProgressBar(
                                      title: 'All Expenses',
                                      spentAmount: item.spentAmount,
                                      budgetLimit: item.limit,
                                      currency: item.budget.currency,
                                    ),
                                  ],
                                ),
                              ),
                            )),
                      ],

                      // Category budgets
                      if (categoryBudgets.isNotEmpty) ...[
                        Text(
                          'Category Targets',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: categoryBudgets.length,
                          separatorBuilder: (context, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = categoryBudgets[index];
                            return AppCard(
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      CategoryAvatar(
                                        name: item.budget.categoryName ?? 'Category',
                                        iconKey: item.budget.categoryIconKey,
                                        colorHex: item.budget.categoryColorHex,
                                        size: 36,
                                        iconSize: 18,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          item.budget.categoryName ?? 'Category',
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: colors.ink,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        icon: Icon(Icons.more_vert, size: 20, color: colors.inkMuted),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        onSelected: (val) {
                                          if (val == 'edit') _openAddBudgetModal(existing: item.budget);
                                          if (val == 'delete') _deleteBudget(item.budget);
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete', style: TextStyle(color: colors.negative)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  BudgetProgressBar(
                                    title: item.budget.categoryName ?? 'Category',
                                    spentAmount: item.spentAmount,
                                    budgetLimit: item.limit,
                                    currency: item.budget.currency,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  );
                },
                loading: () => const Column(
                  children: [
                    AppLoadingSkeleton(height: 120),
                    SizedBox(height: 12),
                    AppLoadingSkeleton(height: 100),
                    SizedBox(height: 12),
                    AppLoadingSkeleton(height: 100),
                  ],
                ),
                error: (err, _) => AppErrorView(
                  message: 'Failed to load budgets',
                  onRetry: () => ref.refresh(budgetProgressListProvider),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    ),
  );
  }
}

class _AddBudgetSheet extends ConsumerStatefulWidget {
  const _AddBudgetSheet({this.existing});

  final BudgetItem? existing;

  @override
  ConsumerState<_AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends ConsumerState<_AddBudgetSheet> {
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  CategoryItem? _selectedCategory;
  bool _isOverall = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _amountController.text = widget.existing!.amount.toStringAsFixed(2);
      _isOverall = widget.existing!.isOverall;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = MoneyFormatter.parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      AppSnackBar.showError(context, message: 'Please enter an amount greater than 0');
      return;
    }

    if (!_isOverall && _selectedCategory == null) {
      AppSnackBar.showError(context, message: 'Please select a category');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final now = DateTime.now();
      final periodStart = DateTime(now.year, now.month, 1);
      final periodEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final user = ref.read(authControllerProvider).value;
      final currency = user?.preferredCurrency ?? 'USD';

      await ref.read(budgetsControllerProvider.notifier).setBudget(
            categoryId: _isOverall ? null : _selectedCategory?.id,
            amount: amount,
            currency: currency,
            periodStart: periodStart,
            periodEnd: periodEnd,
            categoryName: _isOverall ? 'Overall' : _selectedCategory?.name,
            categoryIconKey: _selectedCategory?.iconKey,
            categoryColorHex: _selectedCategory?.colorKey,
          );

      if (mounted) {
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(context, message: 'Budget saved successfully');
      }
    } catch (e) {
      if (mounted) AppSnackBar.showError(context, message: e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final categoriesAsync = ref.watch(categoriesListProvider('expense'));

    final user = ref.watch(authControllerProvider).value;
    final currency = user?.preferredCurrency ?? 'USD';

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.existing != null ? 'Edit Budget' : 'Create Budget',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 16),

            // Target Type (Overall vs Category)
            Row(
              children: [
                Expanded(
                  child: FilterChip(
                    label: const Text('Overall Monthly'),
                    selected: _isOverall,
                    onSelected: (val) => setState(() => _isOverall = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilterChip(
                    label: const Text('Specific Category'),
                    selected: !_isOverall,
                    onSelected: (val) => setState(() => _isOverall = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Category selector if category budget
            if (!_isOverall) ...[
              Text(
                'Category',
                style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: colors.ink),
              ),
              const SizedBox(height: 8),
              categoriesAsync.when(
                data: (categories) {
                  return DropdownButtonFormField<CategoryItem>(
                    initialValue: _selectedCategory,
                    hint: const Text('Select category'),
                    items: categories
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Row(
                                children: [
                                  CategoryAvatar(name: c.name, iconKey: c.iconKey, colorHex: c.colorKey, size: 28),
                                  const SizedBox(width: 8),
                                  Text(c.name),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val),
                    validator: (val) => val == null && !_isOverall ? 'Select category' : null,
                  );
                },
                loading: () => const AppLoadingSkeleton(height: 52),
                error: (error, stack) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 16),
            ],

            // Amount Field
            AppTextField(
              label: 'Monthly Target Amount',
              hint: '500.00',
              controller: _amountController,
              isAmount: true,
              prefixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    MoneyFormatter.getCurrencySymbol(currency),
                    style: TextStyle(fontWeight: FontWeight.w700, color: colors.ink, fontSize: 18),
                  ),
                ),
              ),
              validator: (val) {
                final amount = MoneyFormatter.parseAmount(val ?? '');
                if (amount == null || amount <= 0) return 'Enter amount > 0';
                return null;
              },
            ),
            const SizedBox(height: 24),

            AppButton(
              label: widget.existing != null ? 'Update budget' : 'Create budget',
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
      ),
    );
  }
}
