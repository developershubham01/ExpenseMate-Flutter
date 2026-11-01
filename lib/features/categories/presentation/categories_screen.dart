import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_skeleton.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/category_avatar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../domain/category_item.dart';
import 'categories_controller.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openAddCategoryDialog(String defaultType) {
    showDialog(
      context: context,
      builder: (context) => _AddCategoryDialog(initialType: defaultType),
    );
  }

  Future<void> _deleteCategory(CategoryItem category) async {
    if (category.isDefault) {
      AppSnackBar.showError(context, message: 'System default categories cannot be deleted.');
      return;
    }

    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Delete Category',
      message: 'Are you sure you want to delete category "${category.name}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );

    if (confirmed && mounted) {
      try {
        await ref.read(categoriesControllerProvider.notifier).deleteCategory(category.id);
        if (mounted) AppSnackBar.showSuccess(context, message: 'Category deleted');
      } catch (e) {
        if (mounted) AppSnackBar.showError(context, message: e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final expenseCategories = ref.watch(categoriesListProvider('expense'));
    final incomeCategories = ref.watch(categoriesListProvider('income'));

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppTopBar(
        title: 'Categories',
        showBackButton: true,
        actions: [
          AppIconButton(
            icon: const Icon(Icons.add_rounded),
            semanticLabel: 'Add category',
            onPressed: () {
              _openAddCategoryDialog(_tabController.index == 0 ? 'expense' : 'income');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              labelColor: colors.accent,
              unselectedLabelColor: colors.inkMuted,
              indicatorColor: colors.accent,
              indicatorWeight: 2.5,
              tabs: const [
                Tab(text: 'Expenses'),
                Tab(text: 'Income'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCategoryList(expenseCategories),
                  _buildCategoryList(incomeCategories),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(AsyncValue<List<CategoryItem>> categoriesAsync) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return categoriesAsync.when(
      data: (categories) {
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: categories.length,
          separatorBuilder: (context, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final cat = categories[index];
            return AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  CategoryAvatar(
                    name: cat.name,
                    iconKey: cat.iconKey,
                    colorHex: cat.colorKey,
                    size: 40,
                    iconSize: 20,
                  ),
                  const SizedBox(width: 14),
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
                        if (cat.isDefault)
                          Text(
                            'System default',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.inkMuted,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!cat.isDefault)
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: colors.negative, size: 20),
                      tooltip: 'Delete category',
                      onPressed: () => _deleteCategory(cat),
                    ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(20),
        child: SkeletonList(itemCount: 8, itemHeight: 60),
      ),
      error: (err, _) => AppErrorView(
        message: 'Failed to load categories',
        onRetry: () => ref.refresh(categoriesListProvider(null)),
      ),
    );
  }
}

class _AddCategoryDialog extends ConsumerStatefulWidget {
  const _AddCategoryDialog({required this.initialType});

  final String initialType;

  @override
  ConsumerState<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends ConsumerState<_AddCategoryDialog> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late String _type;
  String _selectedIcon = 'restaurant';
  String _selectedColor = '#FF8A65';
  bool _isLoading = false;

  final List<String> _availableIcons = [
    'restaurant',
    'shopping_cart',
    'directions_car',
    'home',
    'bolt',
    'shopping_bag',
    'medical_services',
    'school',
    'movie',
    'flight',
    'spa',
    'payments',
    'work',
    'store',
    'card_giftcard',
    'savings',
    'more_horiz',
  ];

  final List<String> _availableColors = [
    '#FF8A65',
    '#4DB6AC',
    '#64B5F6',
    '#BA68C8',
    '#FFD54F',
    '#F06292',
    '#E57373',
    '#7986CB',
    '#4CAF50',
    '#FFA726',
    '#78909C',
  ];

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await ref.read(categoriesControllerProvider.notifier).createCategory(
            name: _nameController.text.trim(),
            transactionType: _type,
            iconKey: _selectedIcon,
            colorKey: _selectedColor,
          );
      if (mounted) {
        Navigator.of(context).pop();
        AppSnackBar.showSuccess(context, message: 'Custom category created');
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
      title: Text('New Category', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Category Name',
                hint: 'e.g. Subscriptions, Pet Care',
                controller: _nameController,
                validator: (val) => val == null || val.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              // Type toggle
              Row(
                children: [
                  Expanded(
                    child: FilterChip(
                      label: const Text('Expense'),
                      selected: _type == 'expense',
                      onSelected: (_) => setState(() => _type = 'expense'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilterChip(
                      label: const Text('Income'),
                      selected: _type == 'income',
                      onSelected: (_) => setState(() => _type = 'income'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Icon', style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableIcons.map((iconKey) {
                  final isSel = _selectedIcon == iconKey;
                  return InkWell(
                    onTap: () => setState(() => _selectedIcon = iconKey),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSel ? colors.accentSoft : colors.border.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isSel ? colors.accent : Colors.transparent),
                      ),
                      child: Icon(
                        CategoryAvatar.iconMap[iconKey] ?? Icons.category,
                        size: 20,
                        color: isSel ? colors.accent : colors.ink,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Color Accent', style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableColors.map((hex) {
                  final isSel = _selectedColor == hex;
                  final c = Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
                  return InkWell(
                    onTap: () => setState(() => _selectedColor = hex),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSel ? colors.ink : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: isSel ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                    ),
                  );
                }).toList(),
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
                label: 'Create',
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
