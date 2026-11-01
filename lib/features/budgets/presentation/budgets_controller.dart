import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../data/budgets_repository.dart';
import '../domain/budget_item.dart';

final budgetsRepositoryProvider = Provider<BudgetsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final txRepo = ref.watch(transactionsRepositoryProvider);
  return AppBudgetsRepository(prefs, txRepo);
});

final budgetProgressListProvider = FutureProvider<List<BudgetProgressData>>((ref) async {
  final repo = ref.watch(budgetsRepositoryProvider);
  return repo.getBudgetProgressList();
});

class BudgetsController extends AsyncNotifier<void> {
  late final BudgetsRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(budgetsRepositoryProvider);
  }

  Future<void> setBudget({
    String? categoryId,
    required double amount,
    required String currency,
    required DateTime periodStart,
    required DateTime periodEnd,
    String? categoryName,
    String? categoryIconKey,
    String? categoryColorHex,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = ref.read(authControllerProvider).value;
      final userId = user?.id ?? 'local_user';
      await _repository.setBudget(
        categoryId: categoryId,
        amount: amount,
        currency: currency,
        periodStart: periodStart,
        periodEnd: periodEnd,
        userId: userId,
        categoryName: categoryName,
        categoryIconKey: categoryIconKey,
        categoryColorHex: categoryColorHex,
      );
      ref.invalidate(budgetProgressListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteBudget(String budgetId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteBudget(budgetId);
      ref.invalidate(budgetProgressListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final budgetsControllerProvider =
    AsyncNotifierProvider<BudgetsController, void>(BudgetsController.new);
