import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/formatting/money_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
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
import '../../transactions/domain/transaction_item.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../domain/account_item.dart';
import 'accounts_controller.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  void _openAddAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => const _AddAccountDialog(),
    );
  }

  void _openTransferDialog(List<AccountItem> accounts) {
    if (accounts.length < 2) {
      AppSnackBar.showError(context, message: 'You need at least two accounts to make a transfer.');
      return;
    }
    showDialog(
      context: context,
      builder: (context) => _TransferDialog(accounts: accounts),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final accountsAsync = ref.watch(accountsListProvider);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppTopBar(
        title: 'Accounts & Wallets',
        showBackButton: true,
        actions: [
          AppIconButton(
            icon: const Icon(Icons.swap_horiz_rounded),
            semanticLabel: 'Transfer between accounts',
            onPressed: () {
              accountsAsync.whenData((accounts) => _openTransferDialog(accounts));
            },
          ),
          AppIconButton(
            icon: const Icon(Icons.add_rounded),
            semanticLabel: 'Add account',
            onPressed: _openAddAccountDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: colors.accent,
        backgroundColor: colors.surface,
        onRefresh: () async => ref.refresh(accountsListProvider),
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Financial Accounts',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Track your cash, bank balances, and wallets accurately.',
                style: textTheme.bodyMedium?.copyWith(color: colors.inkMuted),
              ),
              const SizedBox(height: 20),

              accountsAsync.when(
                data: (accounts) {
                  if (accounts.isEmpty) {
                    return AppEmptyState(
                      title: 'No accounts configured',
                      message: 'Add an account to start managing your payment methods.',
                      actionLabel: 'Add account',
                      onAction: _openAddAccountDialog,
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: accounts.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final acc = accounts[index];
                      IconData icon;
                      switch (acc.type) {
                        case 'bank':
                          icon = Icons.account_balance_rounded;
                          break;
                        case 'upi':
                          icon = Icons.qr_code_rounded;
                          break;
                        case 'card':
                          icon = Icons.credit_card_rounded;
                          break;
                        default:
                          icon = Icons.account_balance_wallet_rounded;
                      }

                      return AppCard(
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: colors.accentSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, color: colors.accent, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    acc.name,
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    acc.type.toUpperCase(),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.inkMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 120),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  MoneyFormatter.format(acc.openingBalance, currency: acc.currency),
                                  style: AppTypography.tabularFigures(
                                    textTheme.titleMedium!.copyWith(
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
                  );
                },
                loading: () => const SkeletonList(itemCount: 3, itemHeight: 72),
                error: (err, _) => AppErrorView(
                  message: 'Failed to load accounts',
                  onRetry: () => ref.refresh(accountsListProvider),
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

class _AddAccountDialog extends ConsumerStatefulWidget {
  const _AddAccountDialog();

  @override
  ConsumerState<_AddAccountDialog> createState() => _AddAccountDialogState();
}

class _AddAccountDialogState extends ConsumerState<_AddAccountDialog> {
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _type = 'bank';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final balance = MoneyFormatter.parseAmount(_balanceController.text) ?? 0.0;

    try {
      final user = ref.read(authControllerProvider).value;
      final currency = user?.preferredCurrency ?? 'USD';

      await ref.read(accountsControllerProvider.notifier).createAccount(
            name: _nameController.text.trim(),
            type: _type,
            openingBalance: balance,
            currency: currency,
          );
      if (mounted) {
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(context, message: 'Account created');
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
      title: Text('New Account', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Account Name',
                hint: 'e.g. Chase Checking, Daily Wallet',
                controller: _nameController,
                validator: (val) => val == null || val.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'bank', child: Text('Bank Account')),
                  DropdownMenuItem(value: 'cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'upi', child: Text('UPI / Digital Wallet')),
                  DropdownMenuItem(value: 'card', child: Text('Debit/Credit Card')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (val) => setState(() => _type = val ?? 'bank'),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Opening Balance',
                hint: '0.00',
                controller: _balanceController,
                isAmount: true,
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

class _TransferDialog extends ConsumerStatefulWidget {
  const _TransferDialog({required this.accounts});

  final List<AccountItem> accounts;

  @override
  ConsumerState<_TransferDialog> createState() => _TransferDialogState();
}

class _TransferDialogState extends ConsumerState<_TransferDialog> {
  late AccountItem _fromAccount;
  late AccountItem _toAccount;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fromAccount = widget.accounts.first;
    _toAccount = widget.accounts.length > 1 ? widget.accounts[1] : widget.accounts.first;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fromAccount.id == _toAccount.id) {
      AppSnackBar.showError(context, message: 'Source and destination accounts must be different');
      return;
    }

    final amount = MoneyFormatter.parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      AppSnackBar.showError(context, message: 'Enter a valid transfer amount');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authControllerProvider).value;
      final userId = user?.id ?? 'local_user';
      final currency = user?.preferredCurrency ?? 'USD';

      // Atomic transfer entry: dedicated transfer type transaction
      // As per sections/08_ACCOUNTS_WALLETS.md and DATABASE.md:
      // Transfers are strictly not counted as income or expense!
      final tx = TransactionItem(
        id: const Uuid().v4(),
        userId: userId,
        accountId: _fromAccount.id,
        categoryId: 'transfer',
        type: 'transfer',
        amount: amount,
        currency: currency,
        description: 'Transfer to ${_toAccount.name}: ${_noteController.text.trim()}',
        occurredAt: DateTime.now().toUtc(),
        accountName: _fromAccount.name,
      );

      await ref.read(transactionsControllerProvider.notifier).addTransaction(tx);

      if (mounted) {
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(context, message: 'Transfer recorded successfully');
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
      title: Text('Transfer Funds', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<AccountItem>(
                initialValue: _fromAccount,
                decoration: const InputDecoration(labelText: 'From Account'),
                items: widget.accounts
                    .map((a) => DropdownMenuItem(value: a, child: Text(a.name)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _fromAccount = val);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AccountItem>(
                initialValue: _toAccount,
                decoration: const InputDecoration(labelText: 'To Account'),
                items: widget.accounts
                    .map((a) => DropdownMenuItem(value: a, child: Text(a.name)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _toAccount = val);
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Transfer Amount',
                hint: '0.00',
                controller: _amountController,
                isAmount: true,
                validator: (val) {
                  final amt = MoneyFormatter.parseAmount(val ?? '');
                  if (amt == null || amt <= 0) return 'Enter amount > 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Note (Optional)',
                hint: 'e.g. ATM withdrawal, bill reimbursement',
                controller: _noteController,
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
                label: 'Transfer',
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
