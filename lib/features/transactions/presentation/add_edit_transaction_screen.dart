import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/formatting/date_formatter.dart';
import '../../../core/formatting/money_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_loading_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/category_avatar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../accounts/domain/account_item.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../categories/domain/category_item.dart';
import '../../categories/presentation/categories_controller.dart';
import '../domain/transaction_item.dart';
import 'transactions_controller.dart';

class AddEditTransactionScreen extends ConsumerStatefulWidget {
  const AddEditTransactionScreen({super.key, this.transactionId});

  final String? transactionId;

  @override
  ConsumerState<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends ConsumerState<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _merchantController = TextEditingController();

  String _type = 'expense'; // 'expense' | 'income' | 'transfer'
  DateTime _occurredAt = DateTime.now();
  CategoryItem? _selectedCategory;
  AccountItem? _selectedAccount;
  AccountItem? _targetAccount; // For transfers
  bool _isInit = false;
  bool _isLoading = false;
  TransactionItem? _existingTransaction;

  bool get _isEditing => widget.transactionId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadExistingIfEditing();
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _merchantController.dispose();
    super.dispose();
  }

  void _loadExistingIfEditing() async {
    if (_isInit || !_isEditing) return;
    _isInit = true;

    final repo = ref.read(transactionsRepositoryProvider);
    final tx = await repo.getTransactionById(widget.transactionId!);
    if (tx != null && mounted) {
      setState(() {
        _existingTransaction = tx;
        _type = tx.type;
        _amountController.text = tx.amount.toStringAsFixed(2);
        _descriptionController.text = tx.description;
        _merchantController.text = tx.merchant ?? '';
        _occurredAt = tx.occurredAt;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        final colors = context.appColors;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colors.accent,
              onPrimary: Colors.white,
              surface: colors.surface,
              onSurface: colors.ink,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _occurredAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _occurredAt.hour,
          _occurredAt.minute,
        );
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = MoneyFormatter.parseAmount(_amountController.text);
    if (amount == null || amount <= 0) {
      AppSnackBar.showError(context, message: 'Please enter an amount greater than zero.');
      return;
    }

    if (_selectedCategory == null && _type != 'transfer') {
      AppSnackBar.showError(context, message: 'Please select a category.');
      return;
    }

    if (_selectedAccount == null) {
      AppSnackBar.showError(context, message: 'Please select an account.');
      return;
    }

    if (_type == 'transfer') {
      if (_targetAccount == null) {
        AppSnackBar.showError(context, message: 'Please select a destination account.');
        return;
      }
      if (_targetAccount!.id == _selectedAccount!.id) {
        AppSnackBar.showError(context, message: 'Source and destination accounts must be different.');
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authControllerProvider).value;
      final userId = user?.id ?? 'local_user';
      final currency = user?.preferredCurrency ?? 'USD';

      if (_isEditing && _existingTransaction != null) {
        final updated = _existingTransaction!.copyWith(
          type: _type,
          amount: amount,
          description: _type == 'transfer'
              ? 'Transfer to ${_targetAccount!.name}${_descriptionController.text.trim().isNotEmpty ? ": ${_descriptionController.text.trim()}" : ""}'
              : _descriptionController.text.trim(),
          merchant: _merchantController.text.trim().isNotEmpty
              ? _merchantController.text.trim()
              : null,
          occurredAt: _occurredAt,
          categoryId: _selectedCategory?.id ?? _existingTransaction!.categoryId,
          categoryName: _selectedCategory?.name ?? _existingTransaction!.categoryName,
          categoryIconKey: _selectedCategory?.iconKey ?? _existingTransaction!.categoryIconKey,
          categoryColorHex: _selectedCategory?.colorKey ?? _existingTransaction!.categoryColorHex,
          accountId: _selectedAccount!.id,
          accountName: _selectedAccount!.name,
        );
        await ref.read(transactionsControllerProvider.notifier).updateTransaction(updated);
      } else {
        final newTx = TransactionItem(
          id: const Uuid().v4(),
          userId: userId,
          accountId: _selectedAccount!.id,
          categoryId: _selectedCategory?.id ?? 'default_other',
          type: _type,
          amount: amount,
          currency: currency,
          description: _type == 'transfer'
              ? 'Transfer to ${_targetAccount!.name}${_descriptionController.text.trim().isNotEmpty ? ": ${_descriptionController.text.trim()}" : ""}'
              : _descriptionController.text.trim(),
          merchant: _merchantController.text.trim().isNotEmpty
              ? _merchantController.text.trim()
              : null,
          occurredAt: _occurredAt,
          categoryName: _selectedCategory?.name ?? 'Other',
          categoryIconKey: _selectedCategory?.iconKey,
          categoryColorHex: _selectedCategory?.colorKey,
          accountName: _selectedAccount!.name,
          createdAt: DateTime.now().toUtc(),
        );
        await ref.read(transactionsControllerProvider.notifier).addTransaction(newTx);
      }

      if (mounted) {
        AppSnackBar.showSuccess(
          context,
          message: _isEditing ? 'Transaction updated' : 'Transaction saved',
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.showError(context, message: e.toString());
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDelete() async {
    if (_existingTransaction == null) return;
    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Delete Transaction',
      message:
          'Are you sure you want to delete ${_existingTransaction!.description.isNotEmpty ? _existingTransaction!.description : "this transaction"}? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );

    if (confirmed && mounted) {
      setState(() => _isLoading = true);
      try {
        await ref
            .read(transactionsControllerProvider.notifier)
            .deleteTransaction(_existingTransaction!.id);
        if (mounted) {
          AppSnackBar.showSuccess(context, message: 'Transaction deleted');
          context.pop();
        }
      } catch (e) {
        if (mounted) AppSnackBar.showError(context, message: e.toString());
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final user = ref.watch(authControllerProvider).value;
    final currency = user?.preferredCurrency ?? 'USD';

    final categoriesAsync = ref.watch(categoriesListProvider(_type));
    final accountsAsync = ref.watch(accountsListProvider);

    // Auto-select defaults
    accountsAsync.whenData((accounts) {
      if (_selectedAccount == null && accounts.isNotEmpty) {
        if (_existingTransaction != null) {
          _selectedAccount = accounts.firstWhere(
            (a) => a.id == _existingTransaction!.accountId,
            orElse: () => accounts.first,
          );
        } else {
          _selectedAccount = accounts.first;
        }
      }
    });

    categoriesAsync.whenData((categories) {
      if (_selectedCategory == null && categories.isNotEmpty) {
        if (_existingTransaction != null) {
          _selectedCategory = categories.firstWhere(
            (c) => c.id == _existingTransaction!.categoryId,
            orElse: () => categories.first,
          );
        } else {
          _selectedCategory = categories.first;
        }
      }
    });

    String verbLabel;
    if (_type == 'income') {
      verbLabel = _isEditing ? 'Update income' : 'Save income';
    } else if (_type == 'expense') {
      verbLabel = _isEditing ? 'Update expense' : 'Save expense';
    } else {
      verbLabel = _isEditing ? 'Update transfer' : 'Save transfer';
    }

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppTopBar(
        title: _isEditing ? 'Edit Transaction' : 'Add Transaction',
        showBackButton: true,
        actions: [
          if (_isEditing)
            AppIconButton(
              icon: Icon(Icons.delete_outline_rounded, color: colors.negative),
              semanticLabel: 'Delete transaction',
              onPressed: _handleDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Transaction Type Segmented Switcher
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      _TypeButton(
                        label: 'Expense',
                        isSelected: _type == 'expense',
                        selectedColor: colors.negative,
                        onTap: () {
                          setState(() {
                            _type = 'expense';
                            _selectedCategory = null;
                          });
                        },
                      ),
                      _TypeButton(
                        label: 'Income',
                        isSelected: _type == 'income',
                        selectedColor: colors.positive,
                        onTap: () {
                          setState(() {
                            _type = 'income';
                            _selectedCategory = null;
                          });
                        },
                      ),
                      _TypeButton(
                        label: 'Transfer',
                        isSelected: _type == 'transfer',
                        selectedColor: colors.ink,
                        onTap: () {
                          setState(() {
                            _type = 'transfer';
                            _selectedCategory = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Amount Field
                AppTextField(
                  label: 'Amount',
                  hint: '0.00',
                  controller: _amountController,
                  isAmount: true,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 8),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        MoneyFormatter.getCurrencySymbol(currency),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                      ),
                    ),
                  ),
                  validator: (val) {
                    final amount = MoneyFormatter.parseAmount(val ?? '');
                    if (amount == null || amount <= 0) {
                      return 'Enter an amount greater than 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // 3. Category Picker (for Income & Expense)
                if (_type != 'transfer') ...[
                  Text(
                    'Category',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  categoriesAsync.when(
                    data: (categories) {
                      return AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        onTap: () {
                          _showCategoryPicker(categories);
                        },
                        child: Row(
                          children: [
                            if (_selectedCategory != null)
                              CategoryAvatar(
                                name: _selectedCategory!.name,
                                iconKey: _selectedCategory!.iconKey,
                                colorHex: _selectedCategory!.colorKey,
                                size: 36,
                                iconSize: 18,
                              )
                            else
                              Icon(Icons.category_outlined, color: colors.inkMuted),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedCategory?.name ?? 'Select category',
                                style: textTheme.bodyLarge?.copyWith(
                                  color: _selectedCategory != null ? colors.ink : colors.inkMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_drop_down_rounded, color: colors.inkMuted),
                          ],
                        ),
                      );
                    },
                    loading: () => const AppLoadingSkeleton(height: 52),
                    error: (error, stack) => Text('Failed to load categories', style: TextStyle(color: colors.negative)),
                  ),
                  const SizedBox(height: 20),
                ],

                // 4. Account Picker
                Text(
                  _type == 'transfer' ? 'From Account' : 'Account',
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                accountsAsync.when(
                  data: (accounts) {
                    return AppCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      onTap: () => _showAccountPicker(accounts, isSource: true),
                      child: Row(
                        children: [
                          Icon(Icons.account_balance_wallet_outlined, color: colors.accent, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedAccount?.name ?? 'Select account',
                              style: textTheme.bodyLarge?.copyWith(
                                color: _selectedAccount != null ? colors.ink : colors.inkMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_drop_down_rounded, color: colors.inkMuted),
                        ],
                      ),
                    );
                  },
                  loading: () => const AppLoadingSkeleton(height: 52),
                  error: (error, stack) => Text('Failed to load accounts', style: TextStyle(color: colors.negative)),
                ),
                const SizedBox(height: 20),

                // 5. Target Account (for Transfers)
                if (_type == 'transfer') ...[
                  Text(
                    'To Account',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  accountsAsync.when(
                    data: (accounts) {
                      return AppCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        onTap: () => _showAccountPicker(accounts, isSource: false),
                        child: Row(
                          children: [
                            Icon(Icons.arrow_downward_rounded, color: colors.positive, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _targetAccount?.name ?? 'Select destination account',
                                style: textTheme.bodyLarge?.copyWith(
                                  color: _targetAccount != null ? colors.ink : colors.inkMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_drop_down_rounded, color: colors.inkMuted),
                          ],
                        ),
                      );
                    },
                    loading: () => const AppLoadingSkeleton(height: 52),
                    error: (error, stack) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 20),
                ],

                // 6. Date & Time
                Text(
                  'Date',
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  onTap: _selectDate,
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, color: colors.inkMuted, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          DateFormatter.formatDate(_occurredAt),
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(Icons.edit_calendar_rounded, color: colors.accent, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 7. Merchant & Description
                AppTextField(
                  label: 'Description / Note',
                  hint: 'Dinner with friends, flight tickets, etc.',
                  controller: _descriptionController,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icon(Icons.notes_rounded, color: colors.inkMuted, size: 20),
                ),
                const SizedBox(height: 20),

                AppTextField(
                  label: 'Merchant / Payee (Optional)',
                  hint: 'Starbucks, Amazon, Uber...',
                  controller: _merchantController,
                  textInputAction: TextInputAction.done,
                  prefixIcon: Icon(Icons.storefront_outlined, color: colors.inkMuted, size: 20),
                ),
                const SizedBox(height: 32),

                // Save Button (Verb-led)
                AppButton(
                  label: verbLabel,
                  isLoading: _isLoading,
                  onPressed: _handleSave,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }

  void _showCategoryPicker(List<CategoryItem> categories) {
    AppBottomSheet.show(
      context: context,
      title: 'Select Category',
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory?.id == cat.id;
          return ListTile(
            leading: CategoryAvatar(
              name: cat.name,
              iconKey: cat.iconKey,
              colorHex: cat.colorKey,
            ),
            title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: isSelected ? Icon(Icons.check_rounded, color: context.appColors.accent) : null,
            onTap: () {
              setState(() => _selectedCategory = cat);
              Navigator.of(context).pop();
            },
          );
        },
      ),
    );
  }

  void _showAccountPicker(List<AccountItem> accounts, {required bool isSource}) {
    AppBottomSheet.show(
      context: context,
      title: isSource ? 'Select Account' : 'Select Destination Account',
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: accounts.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final acc = accounts[index];
          final isSelected = isSource ? (_selectedAccount?.id == acc.id) : (_targetAccount?.id == acc.id);
          return ListTile(
            leading: Icon(Icons.account_balance_wallet_rounded, color: context.appColors.accent),
            title: Text(acc.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(acc.type.toUpperCase()),
            trailing: isSelected ? Icon(Icons.check_rounded, color: context.appColors.accent) : null,
            onTap: () {
              setState(() {
                if (isSource) {
                  _selectedAccount = acc;
                } else {
                  _targetAccount = acc;
                }
              });
              Navigator.of(context).pop();
            },
          );
        },
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? selectedColor.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.labelMedium?.copyWith(
              color: isSelected ? selectedColor : colors.inkMuted,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
