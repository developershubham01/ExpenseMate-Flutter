import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/transactions_repository.dart';
import '../domain/transaction_item.dart';

final transactionsRepositoryProvider = Provider<TransactionsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppTransactionsRepository(prefs);
});

class TransactionFilterParams {
  const TransactionFilterParams({
    this.startDate,
    this.endDate,
    this.type,
    this.categoryId,
    this.accountId,
    this.searchQuery,
    this.limit = 50,
    this.offset = 0,
  });

  final DateTime? startDate;
  final DateTime? endDate;
  final String? type;
  final String? categoryId;
  final String? accountId;
  final String? searchQuery;
  final int limit;
  final int offset;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionFilterParams &&
          runtimeType == other.runtimeType &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          type == other.type &&
          categoryId == other.categoryId &&
          accountId == other.accountId &&
          searchQuery == other.searchQuery &&
          limit == other.limit &&
          offset == other.offset;

  @override
  int get hashCode => Object.hash(
        startDate,
        endDate,
        type,
        categoryId,
        accountId,
        searchQuery,
        limit,
        offset,
      );
}

final transactionsListProvider = FutureProvider.family<List<TransactionItem>, TransactionFilterParams>(
  (ref, params) async {
    final repo = ref.watch(transactionsRepositoryProvider);
    return repo.getTransactions(
      startDate: params.startDate,
      endDate: params.endDate,
      type: params.type,
      categoryId: params.categoryId,
      accountId: params.accountId,
      searchQuery: params.searchQuery,
      limit: params.limit,
      offset: params.offset,
    );
  },
);

final financialTotalsProvider = FutureProvider.family<FinancialTotals, ({DateTime? start, DateTime? end})>(
  (ref, period) async {
    final repo = ref.watch(transactionsRepositoryProvider);
    return repo.calculateTotals(startDate: period.start, endDate: period.end);
  },
);

class TransactionsController extends AsyncNotifier<void> {
  late final TransactionsRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(transactionsRepositoryProvider);
  }

  Future<void> addTransaction(TransactionItem transaction) async {
    state = const AsyncValue.loading();
    try {
      final user = ref.read(authControllerProvider).value;
      final userId = user?.id ?? 'local_user';
      final effective = transaction.copyWith(userId: userId);
      await _repository.addTransaction(effective);

      ref.invalidate(transactionsListProvider);
      ref.invalidate(financialTotalsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateTransaction(TransactionItem transaction) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateTransaction(transaction);
      ref.invalidate(transactionsListProvider);
      ref.invalidate(financialTotalsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteTransaction(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteTransaction(id);
      ref.invalidate(transactionsListProvider);
      ref.invalidate(financialTotalsProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final transactionsControllerProvider =
    AsyncNotifierProvider<TransactionsController, void>(TransactionsController.new);
