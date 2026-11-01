import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/categories_repository.dart';
import '../domain/category_item.dart';

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppCategoriesRepository(prefs);
});

final categoriesListProvider =
    FutureProvider.family<List<CategoryItem>, String?>((ref, type) async {
  final repo = ref.watch(categoriesRepositoryProvider);
  return repo.getCategories(type: type);
});

class CategoriesController extends AsyncNotifier<void> {
  late final CategoriesRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.watch(categoriesRepositoryProvider);
  }

  Future<CategoryItem> createCategory({
    required String name,
    required String transactionType,
    required String iconKey,
    required String colorKey,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = ref.read(authControllerProvider).value;
      final userId = user?.id ?? 'local_user';
      final item = await _repository.createCategory(
        name: name,
        transactionType: transactionType,
        iconKey: iconKey,
        colorKey: colorKey,
        userId: userId,
      );
      ref.invalidate(categoriesListProvider);
      state = const AsyncValue.data(null);
      return item;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateCategory(CategoryItem category) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateCategory(category);
      ref.invalidate(categoriesListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteCategory(categoryId);
      ref.invalidate(categoriesListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final categoriesControllerProvider =
    AsyncNotifierProvider<CategoriesController, void>(CategoriesController.new);
