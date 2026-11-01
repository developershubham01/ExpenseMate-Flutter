import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/formatting/date_formatter.dart';
import '../../../core/formatting/money_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/savings_goal_item.dart';
import 'goals_controller.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  void _openAddGoalModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 640),
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _AddGoalSheet(),
    );
  }

  void _openContributeModal(SavingsGoalItem goal) {
    showDialog(
      context: context,
      builder: (context) => _ContributeDialog(goal: goal),
    );
  }

  Future<void> _deleteGoal(SavingsGoalItem goal) async {
    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Delete Goal',
      message: 'Are you sure you want to delete savings goal "${goal.name}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );

    if (confirmed && mounted) {
      try {
        await ref.read(goalsControllerProvider.notifier).deleteGoal(goal.id);
        if (mounted) AppSnackBar.showSuccess(context, message: 'Goal deleted');
      } catch (e) {
        if (mounted) AppSnackBar.showError(context, message: e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final goalsAsync = ref.watch(goalsListProvider);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppTopBar(
        title: 'Savings Goals',
        showBackButton: true,
        actions: [
          AppIconButton(
            icon: const Icon(Icons.add_rounded),
            semanticLabel: 'Add savings goal',
            onPressed: _openAddGoalModal,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: colors.accent,
        backgroundColor: colors.surface,
        onRefresh: () async => ref.refresh(goalsListProvider),
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Financial Goals',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Set targets for future milestones and record your contributions.',
                style: textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
              ),
              const SizedBox(height: 20),

              goalsAsync.when(
                data: (goals) {
                  if (goals.isEmpty) {
                    return AppEmptyState(
                      title: 'No savings goals set',
                      message: 'Create a savings goal to start tracking progress towards big purchases or rainy day funds.',
                      actionLabel: 'Create goal',
                      onAction: _openAddGoalModal,
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: goals.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final goal = goals[index];
                      final isCompleted = goal.currentAmount >= goal.targetAmount;

                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        goal.name,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: colors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Target date: ${DateFormatter.formatDate(goal.targetDate)}',
                                        style: textTheme.labelSmall?.copyWith(color: colors.inkMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline_rounded, color: colors.negative, size: 20),
                                  tooltip: 'Delete goal',
                                  onPressed: () => _deleteGoal(goal),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Progress bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: goal.progressRatio,
                                minHeight: 8,
                                backgroundColor: colors.border,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isCompleted ? colors.positive : colors.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '${MoneyFormatter.format(goal.currentAmount, currency: goal.currency)} of ${MoneyFormatter.format(goal.targetAmount, currency: goal.currency)}',
                                      style: AppTypography.tabularFigures(
                                        textTheme.bodyMedium!.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: colors.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${goal.progressPercentage}%',
                                  style: AppTypography.tabularFigures(
                                    textTheme.labelMedium!.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: isCompleted ? colors.positive : colors.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (!isCompleted)
                              AppButton(
                                label: 'Add contribution',
                                variant: AppButtonVariant.secondary,
                                onPressed: () => _openContributeModal(goal),
                              )
                            else
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: colors.positiveSoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Goal Achieved!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: colors.positive,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const SkeletonList(itemCount: 3, itemHeight: 140),
                error: (err, _) => AppErrorView(
                  message: 'Failed to load savings goals',
                  onRetry: () => ref.refresh(goalsListProvider),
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

class _AddGoalSheet extends ConsumerStatefulWidget {
  const _AddGoalSheet();

  @override
  ConsumerState<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends ConsumerState<_AddGoalSheet> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime _targetDate = DateTime.now().add(const Duration(days: 90));
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = MoneyFormatter.parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      AppSnackBar.showError(context, message: 'Target amount must be greater than 0');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authControllerProvider).value;
      final currency = user?.preferredCurrency ?? 'USD';

      await ref.read(goalsControllerProvider.notifier).createGoal(
            name: _nameController.text.trim(),
            targetAmount: amount,
            targetDate: _targetDate,
            currency: currency,
          );
      if (mounted) {
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(context, message: 'Savings goal created');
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
                decoration: BoxDecoration(color: colors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Create Savings Goal', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Goal Name',
              hint: 'e.g. Emergency Fund, New Laptop',
              controller: _nameController,
              validator: (val) => val == null || val.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Target Amount',
              hint: '1000.00',
              controller: _amountController,
              isAmount: true,
              validator: (val) {
                final amt = MoneyFormatter.parseAmount(val ?? '');
                if (amt == null || amt <= 0) return 'Enter amount > 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text('Target Date', style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            AppCard(
              onTap: _selectTargetDate,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 20, color: colors.inkMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(DateFormatter.formatDate(_targetDate), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Icon(Icons.edit_calendar_rounded, size: 20, color: colors.accent),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Save goal',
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

class _ContributeDialog extends ConsumerStatefulWidget {
  const _ContributeDialog({required this.goal});

  final SavingsGoalItem goal;

  @override
  ConsumerState<_ContributeDialog> createState() => _ContributeDialogState();
}

class _ContributeDialogState extends ConsumerState<_ContributeDialog> {
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = MoneyFormatter.parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      AppSnackBar.showError(context, message: 'Contribution must be greater than 0');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(goalsControllerProvider.notifier).addContribution(
            goalId: widget.goal.id,
            amount: amount,
          );
      if (mounted) {
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(context, message: 'Contribution added');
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

    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.border),
      ),
      title: Text('Add Contribution', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add funds to "${widget.goal.name}". Remaining: ${MoneyFormatter.format(widget.goal.remainingAmount, currency: widget.goal.currency)}',
                style: textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Contribution Amount',
                hint: '50.00',
                controller: _amountController,
                isAmount: true,
                validator: (val) {
                  final amt = MoneyFormatter.parseAmount(val ?? '');
                  if (amt == null || amt <= 0) return 'Enter amount > 0';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: 'Save',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

