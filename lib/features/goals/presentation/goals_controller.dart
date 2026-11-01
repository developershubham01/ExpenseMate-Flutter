import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/savings_goals_repository.dart';
import '../domain/savings_goal_item.dart';

final goalsRepositoryProvider = Provider<SavingsGoalsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppSavingsGoalsRepository(prefs);
});

final goalsListProvider = FutureProvider<List<SavingsGoalItem>>((ref) async {
  final repo = ref.watch(goalsRepositoryProvider);
  return repo.getGoals();
});

class GoalsController extends AsyncNotifier<void> {
  late final SavingsGoalsRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(goalsRepositoryProvider);
  }

  Future<void> createGoal({
    required String name,
    required double targetAmount,
    required DateTime targetDate,
    required String currency,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = ref.read(authControllerProvider).value;
      final userId = user?.id ?? 'local_user';
      await _repository.createGoal(
        name: name,
        targetAmount: targetAmount,
        targetDate: targetDate,
        currency: currency,
        userId: userId,
      );
      ref.invalidate(goalsListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> addContribution({required String goalId, required double amount}) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addContribution(goalId: goalId, amount: amount);
      ref.invalidate(goalsListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteGoal(String goalId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteGoal(goalId);
      ref.invalidate(goalsListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final goalsControllerProvider =
    AsyncNotifierProvider<GoalsController, void>(GoalsController.new);
