import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/formatting/date_formatter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chips.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_loading_skeleton.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../categories/presentation/categories_controller.dart';
import '../domain/transaction_item.dart';
import 'transactions_controller.dart';

class TransactionsListScreen extends ConsumerStatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  ConsumerState<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends ConsumerState<TransactionsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedType; // null = all, 'expense', 'income', 'transfer'
  String? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  TransactionFilterParams get _currentParams => TransactionFilterParams(
        type: _selectedType,
        categoryId: _selectedCategoryId,
        searchQuery: _searchController.text,
        limit: 100,
      );

  int get _activeFilterCount {
    int count = 0;
    if (_selectedType != null) count++;
    if (_selectedCategoryId != null) count++;
    if (_searchController.text.trim().isNotEmpty) count++;
    return count;
  }

  void _clearFilters() {
    setState(() {
      _selectedType = null;
      _selectedCategoryId = null;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final categoriesAsync = ref.watch(categoriesListProvider(null));
    final transactionsAsync = ref.watch(transactionsListProvider(_currentParams));

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: colors.canvas,
        elevation: 0,
        title: Text(
          'Transactions',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.ink,
          ),
        ),
        actions: [
          AppIconButton(
            icon: const Icon(Icons.add_rounded),
            semanticLabel: 'Add transaction',
            onPressed: () => context.push('/transactions/add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
          // Search & Filter header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search merchant, note, description...',
                    prefixIcon: Icon(Icons.search_rounded, color: colors.inkMuted, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded, color: colors.inkMuted, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: colors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                // Type Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      AppFilterChip(
                        label: 'All',
                        isSelected: _selectedType == null,
                        onSelected: (_) => setState(() => _selectedType = null),
                      ),
                      const SizedBox(width: 8),
                      AppFilterChip(
                        label: 'Expense',
                        isSelected: _selectedType == 'expense',
                        onSelected: (val) => setState(() => _selectedType = val ? 'expense' : null),
                      ),
                      const SizedBox(width: 8),
                      AppFilterChip(
                        label: 'Income',
                        isSelected: _selectedType == 'income',
                        onSelected: (val) => setState(() => _selectedType = val ? 'income' : null),
                      ),
                      const SizedBox(width: 8),
                      AppFilterChip(
                        label: 'Transfer',
                        isSelected: _selectedType == 'transfer',
                        onSelected: (val) => setState(() => _selectedType = val ? 'transfer' : null),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Category Filter Chips
                categoriesAsync.when(
                  data: (categories) {
                    final filteredCats = _selectedType != null
                        ? categories.where((c) => c.transactionType == _selectedType).toList()
                        : categories;
                    if (filteredCats.isEmpty) return const SizedBox.shrink();
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: filteredCats.map((cat) {
                          final isSelected = _selectedCategoryId == cat.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: AppFilterChip(
                              label: cat.name,
                              isSelected: isSelected,
                              onSelected: (val) {
                                setState(() {
                                  _selectedCategoryId = val ? cat.id : null;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (error, stack) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 8),
                FilterBarHeader(
                  activeCount: _activeFilterCount,
                  onClearAll: _clearFilters,
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Transaction list grouped by date
          Expanded(
            child: transactionsAsync.when(
              data: (list) {
                if (list.isEmpty) {
                  return AppEmptyState(
                    title: _activeFilterCount > 0 ? 'No matching transactions' : 'No transactions recorded',
                    message: _activeFilterCount > 0
                        ? 'Try clearing active filters to see all entries.'
                        : 'Tap the button below to add your first transaction.',
                    isFiltered: _activeFilterCount > 0,
                    actionLabel: _activeFilterCount > 0 ? 'Clear filters' : 'Add transaction',
                    onAction: _activeFilterCount > 0 ? _clearFilters : () => context.push('/transactions/add'),
                  );
                }

                // Group by relative date
                final Map<String, List<TransactionItem>> grouped = {};
                for (final item in list) {
                  final header = DateFormatter.formatRelativeHeader(item.occurredAt);
                  grouped.putIfAbsent(header, () => []).add(item);
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  itemCount: grouped.keys.length,
                  itemBuilder: (context, groupIndex) {
                    final header = grouped.keys.elementAt(groupIndex);
                    final groupItems = grouped[header]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, top: 12, bottom: 8),
                          child: Text(
                            header,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.inkMuted,
                            ),
                          ),
                        ),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: groupItems.length,
                            separatorBuilder: (context, _) => const Divider(height: 1),
                            itemBuilder: (context, itemIndex) {
                              final tx = groupItems[itemIndex];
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
                        ),
                      ],
                    );
                  },
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(itemCount: 6, itemHeight: 68),
              ),
              error: (err, _) => AppErrorView(
                message: 'Failed to load transactions',
                onRetry: () => ref.refresh(transactionsListProvider(_currentParams)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }
}
