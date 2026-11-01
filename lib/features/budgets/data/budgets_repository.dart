import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/config/supabase_config.dart';
import '../../transactions/data/transactions_repository.dart';
import '../domain/budget_item.dart';

const _kBudgetsKey = 'expense_mate_budgets';

abstract class BudgetsRepository {
  Future<List<BudgetItem>> getBudgets();
  Future<BudgetItem> setBudget({
    String? categoryId,
    required double amount,
    required String currency,
    required DateTime periodStart,
    required DateTime periodEnd,
    required String userId,
    String? categoryName,
    String? categoryIconKey,
    String? categoryColorHex,
  });
  Future<void> deleteBudget(String budgetId);
  Future<List<BudgetProgressData>> getBudgetProgressList();
}

class AppBudgetsRepository implements BudgetsRepository {
  AppBudgetsRepository(this._prefs, this._transactionsRepo);

  final SharedPreferences _prefs;
  final TransactionsRepository _transactionsRepo;

  @override
  Future<List<BudgetItem>> getBudgets() async {
    List<BudgetItem> list = [];

    if (SupabaseConfig.isConfigured) {
      try {
        final res = await Supabase.instance.client
            .from('budgets')
            .select('*, categories(name, icon_key, color_key)');
        list = (res as List).map((row) {
          final map = Map<String, dynamic>.from(row as Map);
          if (map['categories'] != null) {
            final cat = map['categories'] as Map;
            map['category_name'] = cat['name'];
            map['category_icon_key'] = cat['icon_key'];
            map['category_color_hex'] = cat['color_key'];
          }
          return BudgetItem.fromMap(map);
        }).toList();
      } catch (e) {
        debugPrint('Error fetching budgets from Supabase: $e');
        list = await _loadLocal();
      }
    } else {
      list = await _loadLocal();
    }

    return list;
  }

  @override
  Future<BudgetItem> setBudget({
    String? categoryId,
    required double amount,
    required String currency,
    required DateTime periodStart,
    required DateTime periodEnd,
    required String userId,
    String? categoryName,
    String? categoryIconKey,
    String? categoryColorHex,
  }) async {
    if (amount <= 0) throw const FormatException('Budget amount must be greater than zero');
    if (periodEnd.isBefore(periodStart)) {
      throw const FormatException('Period end cannot be before period start');
    }

    final budget = BudgetItem(
      id: const Uuid().v4(),
      userId: userId,
      categoryId: categoryId,
      amount: amount,
      currency: currency,
      periodStart: periodStart,
      periodEnd: periodEnd,
      createdAt: DateTime.now().toUtc(),
      categoryName: categoryName,
      categoryIconKey: categoryIconKey,
      categoryColorHex: categoryColorHex,
    );

    if (SupabaseConfig.isConfigured) {
      try {
        final payload = budget.toMap();
        await Supabase.instance.client.from('budgets').insert(payload);
      } catch (e) {
        debugPrint('Supabase budget insert error: $e');
      }
    }

    final local = await _loadLocal();
    // Replace existing if same category and period
    local.removeWhere((b) =>
        b.categoryId == categoryId &&
        b.periodStart.year == periodStart.year &&
        b.periodStart.month == periodStart.month);
    local.add(budget);
    await _saveLocal(local);

    return budget;
  }

  @override
  Future<void> deleteBudget(String budgetId) async {
    if (SupabaseConfig.isConfigured) {
      try {
        await Supabase.instance.client.from('budgets').delete().eq('id', budgetId);
      } catch (e) {
        debugPrint('Supabase budget delete error: $e');
      }
    }

    final local = await _loadLocal();
    local.removeWhere((b) => b.id == budgetId);
    await _saveLocal(local);
  }

  @override
  Future<List<BudgetProgressData>> getBudgetProgressList() async {
    final budgets = await getBudgets();
    final progressList = <BudgetProgressData>[];

    for (final budget in budgets) {
      final transactions = await _transactionsRepo.getTransactions(
        startDate: budget.periodStart,
        endDate: budget.periodEnd,
        type: 'expense',
        categoryId: budget.categoryId,
      );

      double spent = 0.0;
      for (final t in transactions) {
        if (!t.isDeleted && t.type == 'expense') {
          spent += t.amount;
        }
      }

      final limit = budget.amount;
      final remaining = limit - spent;
      final ratio = limit > 0 ? spent / limit : 0.0;
      final percentage = (ratio * 100).round();
      final isExceeded = spent > limit;
      final isApproaching = !isExceeded && ratio >= 0.75;

      progressList.add(
        BudgetProgressData(
          budget: budget,
          spentAmount: double.parse(spent.toStringAsFixed(2)),
          limit: limit,
          remaining: double.parse(remaining.toStringAsFixed(2)),
          percentage: percentage,
          isExceeded: isExceeded,
          isApproaching: isApproaching,
        ),
      );
    }

    return progressList;
  }

  Future<List<BudgetItem>> _loadLocal() async {
    final raw = _prefs.getString(_kBudgetsKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => BudgetItem.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveLocal(List<BudgetItem> list) async {
    final raw = jsonEncode(list.map((b) => b.toMap()).toList());
    await _prefs.setString(_kBudgetsKey, raw);
  }
}

