import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../data/auth_repository.dart';
import '../domain/user_profile.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppAuthRepository(prefs);
});

class AuthController extends AsyncNotifier<UserProfile?> {
  late final AuthRepository _repository;

  @override
  Future<UserProfile?> build() async {
    _repository = ref.watch(authRepositoryProvider);
    return _repository.getCurrentUser();
  }

  bool get isOnboardingCompleted => _repository.isOnboardingCompleted();

  Future<void> completeOnboarding() async {
    await _repository.setOnboardingCompleted();
  }

  Future<void> checkCurrentUser() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getCurrentUser());
  }

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _repository.signIn(email: email, password: password),
    );
    if (state.hasError) throw state.error!;
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _repository.signUp(
        email: email,
        password: password,
        displayName: displayName,
      ),
    );
    if (state.hasError) throw state.error!;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = const AsyncValue.data(null);
  }

  Future<void> resetPassword({required String email}) async {
    await _repository.resetPassword(email: email);
  }

  Future<void> updateProfile({
    required String displayName,
    required String preferredCurrency,
  }) async {
    await _repository.updateProfile(
      displayName: displayName,
      preferredCurrency: preferredCurrency,
    );
    await checkCurrentUser();
  }

  Future<void> deleteAccount() async {
    await _repository.deleteAccount();
    state = const AsyncValue.data(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, UserProfile?>(AuthController.new);
