import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/config/supabase_config.dart';
import '../domain/category_item.dart';

const _kCustomCategoriesKey = 'expense_mate_custom_categories';

abstract class CategoriesRepository {
  Future<List<CategoryItem>> getCategories({String? type});
  Future<CategoryItem> createCategory({
    required String name,
    required String transactionType,
    required String iconKey,
    required String colorKey,
    required String userId,
  });
  Future<void> updateCategory(CategoryItem category);
  Future<void> deleteCategory(String categoryId);
}

class AppCategoriesRepository implements CategoriesRepository {
  AppCategoriesRepository(this._prefs);

  final SharedPreferences _prefs;

  static final List<CategoryItem> defaultCategories = [
    // Expenses
    const CategoryItem(
      id: 'default_food',
      name: 'Food',
      transactionType: 'expense',
      iconKey: 'restaurant',
      colorKey: '#FF8A65',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_groceries',
      name: 'Groceries',
      transactionType: 'expense',
      iconKey: 'shopping_cart',
      colorKey: '#4DB6AC',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_transport',
      name: 'Transport',
      transactionType: 'expense',
      iconKey: 'directions_car',
      colorKey: '#64B5F6',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_housing',
      name: 'Housing',
      transactionType: 'expense',
      iconKey: 'home',
      colorKey: '#BA68C8',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_utilities',
      name: 'Utilities',
      transactionType: 'expense',
      iconKey: 'bolt',
      colorKey: '#FFD54F',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_shopping',
      name: 'Shopping',
      transactionType: 'expense',
      iconKey: 'shopping_bag',
      colorKey: '#F06292',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_health',
      name: 'Health',
      transactionType: 'expense',
      iconKey: 'medical_services',
      colorKey: '#E57373',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_education',
      name: 'Education',
      transactionType: 'expense',
      iconKey: 'school',
      colorKey: '#7986CB',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_entertainment',
      name: 'Entertainment',
      transactionType: 'expense',
      iconKey: 'movie',
      colorKey: '#A1887F',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_travel',
      name: 'Travel',
      transactionType: 'expense',
      iconKey: 'flight',
      colorKey: '#4DD0E1',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_personal_care',
      name: 'Personal care',
      transactionType: 'expense',
      iconKey: 'spa',
      colorKey: '#81C784',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_expense_other',
      name: 'Other',
      transactionType: 'expense',
      iconKey: 'more_horiz',
      colorKey: '#90A4AE',
      isDefault: true,
    ),
    // Incomes
    const CategoryItem(
      id: 'default_salary',
      name: 'Salary',
      transactionType: 'income',
      iconKey: 'payments',
      colorKey: '#4CAF50',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_freelance',
      name: 'Freelance',
      transactionType: 'income',
      iconKey: 'work',
      colorKey: '#26A69A',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_business',
      name: 'Business',
      transactionType: 'income',
      iconKey: 'store',
      colorKey: '#42A5F5',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_gift',
      name: 'Gift',
      transactionType: 'income',
      iconKey: 'card_giftcard',
      colorKey: '#AB47BC',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_interest',
      name: 'Interest',
      transactionType: 'income',
      iconKey: 'savings',
      colorKey: '#FFA726',
      isDefault: true,
    ),
    const CategoryItem(
      id: 'default_income_other',
      name: 'Other',
      transactionType: 'income',
      iconKey: 'account_balance_wallet',
      colorKey: '#78909C',
      isDefault: true,
    ),
  ];

  @override
  Future<List<CategoryItem>> getCategories({String? type}) async {
    List<CategoryItem> results = List.from(defaultCategories);

    if (SupabaseConfig.isConfigured) {
      try {
        final query = Supabase.instance.client.from('categories').select();
        final res = await query;
        final list = (res as List).map((e) => CategoryItem.fromMap(e as Map<String, dynamic>)).toList();
        if (list.isNotEmpty) {
          results = list;
        }
      } catch (e) {
        debugPrint('Error loading categories from Supabase: $e');
      }
    } else {
      final raw = _prefs.getString(_kCustomCategoriesKey);
      if (raw != null) {
        try {
          final list = (jsonDecode(raw) as List)
              .map((e) => CategoryItem.fromMap(e as Map<String, dynamic>))
              .toList();
          results.addAll(list);
        } catch (_) {}
      }
    }

    if (type != null) {
      return results.where((c) => c.transactionType == type).toList();
    }
    return results;
  }

  @override
  Future<CategoryItem> createCategory({
    required String name,
    required String transactionType,
    required String iconKey,
    required String colorKey,
    required String userId,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const FormatException('Category name cannot be empty');

    final category = CategoryItem(
      id: const Uuid().v4(),
      userId: userId,
      name: cleanName,
      transactionType: transactionType,
      iconKey: iconKey,
      colorKey: colorKey,
      isDefault: false,
      createdAt: DateTime.now().toUtc(),
    );

    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client.from('categories').insert(category.toMap());
    } else {
      final current = await _loadLocalCustom();
      current.add(category);
      await _saveLocalCustom(current);
    }

    return category;
  }

  @override
  Future<void> updateCategory(CategoryItem category) async {
    if (category.isDefault) {
      throw const FormatException('System categories cannot be edited');
    }
    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client
          .from('categories')
          .update(category.toMap())
          .eq('id', category.id);
    } else {
      final current = await _loadLocalCustom();
      final index = current.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        current[index] = category;
        await _saveLocalCustom(current);
      }
    }
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final isDefault = defaultCategories.any((c) => c.id == categoryId);
    if (isDefault) {
      throw const FormatException('System categories cannot be deleted');
    }

    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client.from('categories').delete().eq('id', categoryId);
    } else {
      final current = await _loadLocalCustom();
      current.removeWhere((c) => c.id == categoryId);
      await _saveLocalCustom(current);
    }
  }

  Future<List<CategoryItem>> _loadLocalCustom() async {
    final raw = _prefs.getString(_kCustomCategoriesKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => CategoryItem.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveLocalCustom(List<CategoryItem> list) async {
    final raw = jsonEncode(list.map((c) => c.toMap()).toList());
    await _prefs.setString(_kCustomCategoriesKey, raw);
  }
}

