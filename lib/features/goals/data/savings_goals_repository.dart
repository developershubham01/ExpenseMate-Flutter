import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/config/supabase_config.dart';
import '../domain/savings_goal_item.dart';

const _kGoalsKey = 'expense_mate_savings_goals';

abstract class SavingsGoalsRepository {
  Future<List<SavingsGoalItem>> getGoals();
  Future<SavingsGoalItem> createGoal({
    required String name,
    required double targetAmount,
    required DateTime targetDate,
    required String currency,
    required String userId,
  });
  Future<void> addContribution({required String goalId, required double amount});
  Future<void> deleteGoal(String goalId);
}

class AppSavingsGoalsRepository implements SavingsGoalsRepository {
  AppSavingsGoalsRepository(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<List<SavingsGoalItem>> getGoals() async {
    List<SavingsGoalItem> list = [];

    if (SupabaseConfig.isConfigured) {
      try {
        final res = await Supabase.instance.client.from('savings_goals').select();
        list = (res as List).map((row) => SavingsGoalItem.fromMap(row as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint('Error fetching goals: $e');
        list = await _loadLocal();
      }
    } else {
      list = await _loadLocal();
    }

    return list;
  }

  @override
  Future<SavingsGoalItem> createGoal({
    required String name,
    required double targetAmount,
    required DateTime targetDate,
    required String currency,
    required String userId,
  }) async {
    if (targetAmount <= 0) throw const FormatException('Target amount must be > 0');

    final goal = SavingsGoalItem(
      id: const Uuid().v4(),
      userId: userId,
      name: name.trim(),
      targetAmount: targetAmount,
      currentAmount: 0.0,
      currency: currency,
      targetDate: targetDate,
      status: 'active',
      createdAt: DateTime.now().toUtc(),
    );

    if (SupabaseConfig.isConfigured) {
      try {
        await Supabase.instance.client.from('savings_goals').insert(goal.toMap());
      } catch (e) {
        debugPrint('Supabase insert goal error: $e');
      }
    }

    final local = await _loadLocal();
    local.add(goal);
    await _saveLocal(local);

    return goal;
  }

  @override
  Future<void> addContribution({required String goalId, required double amount}) async {
    if (amount <= 0) throw const FormatException('Contribution must be > 0');

    final local = await _loadLocal();
    final idx = local.indexWhere((g) => g.id == goalId);
    if (idx != -1) {
      final current = local[idx];
      final newAmt = current.currentAmount + amount;
      final updated = current.copyWith(
        currentAmount: double.parse(newAmt.toStringAsFixed(2)),
        status: newAmt >= current.targetAmount ? 'completed' : current.status,
      );
      local[idx] = updated;
      await _saveLocal(local);

      if (SupabaseConfig.isConfigured) {
        try {
          await Supabase.instance.client.from('savings_goals').update({
            'current_amount': updated.currentAmount,
            'status': updated.status,
          }).eq('id', goalId);
        } catch (e) {
          debugPrint('Supabase goal contribution error: $e');
        }
      }
    }
  }

  @override
  Future<void> deleteGoal(String goalId) async {
    if (SupabaseConfig.isConfigured) {
      try {
        await Supabase.instance.client.from('savings_goals').delete().eq('id', goalId);
      } catch (e) {
        debugPrint('Supabase goal delete error: $e');
      }
    }

    final local = await _loadLocal();
    local.removeWhere((g) => g.id == goalId);
    await _saveLocal(local);
  }

  Future<List<SavingsGoalItem>> _loadLocal() async {
    final raw = _prefs.getString(_kGoalsKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => SavingsGoalItem.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveLocal(List<SavingsGoalItem> list) async {
    final raw = jsonEncode(list.map((g) => g.toMap()).toList());
    await _prefs.setString(_kGoalsKey, raw);
  }
}

