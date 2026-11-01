import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/accounts_repository.dart';
import '../domain/account_item.dart';

final accountsRepositoryProvider = Provider<AccountsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppAccountsRepository(prefs);
});

final accountsListProvider = FutureProvider<List<AccountItem>>((ref) async {
  final repo = ref.watch(accountsRepositoryProvider);
  return repo.getAccounts();
});

class AccountsController extends AsyncNotifier<void> {
  late final AccountsRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(accountsRepositoryProvider);
  }

  Future<AccountItem> createAccount({
    required String name,
    required String type,
    required double openingBalance,
    required String currency,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = ref.read(authControllerProvider).value;
      final userId = user?.id ?? 'local_user';
      final item = await _repository.createAccount(
        name: name,
        type: type,
        openingBalance: openingBalance,
        currency: currency,
        userId: userId,
      );
      ref.invalidate(accountsListProvider);
      state = const AsyncValue.data(null);
      return item;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateAccount(AccountItem account) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateAccount(account);
      ref.invalidate(accountsListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> archiveAccount(String accountId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.archiveAccount(accountId);
      ref.invalidate(accountsListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final accountsControllerProvider =
    AsyncNotifierProvider<AccountsController, void>(AccountsController.new);
