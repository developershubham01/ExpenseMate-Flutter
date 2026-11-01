import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../domain/transaction_item.dart';

const _kTransactionsKey = 'expense_mate_transactions';

class FinancialTotals {
  const FinancialTotals({
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
  });

  final double totalIncome;
  final double totalExpense;
  final double netBalance;
}

abstract class TransactionsRepository {
  Future<List<TransactionItem>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    String? categoryId,
    String? accountId,
    String? searchQuery,
    int? limit,
    int? offset,
  });
  Future<TransactionItem?> getTransactionById(String id);
  Future<void> addTransaction(TransactionItem transaction);
  Future<void> updateTransaction(TransactionItem transaction);
  Future<void> deleteTransaction(String id);
  Future<FinancialTotals> calculateTotals({DateTime? startDate, DateTime? endDate});
}

class AppTransactionsRepository implements TransactionsRepository {
  AppTransactionsRepository(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<List<TransactionItem>> getTransactions({
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    String? categoryId,
    String? accountId,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    List<TransactionItem> items = [];

    if (SupabaseConfig.isConfigured) {
      try {
        dynamic query = Supabase.instance.client
            .from('transactions')
            .select('*, categories(name, icon_key, color_key), accounts(name)')
            .isFilter('deleted_at', null);

        if (startDate != null) {
          query = query.gte('occurred_at', startDate.toUtc().toIso8601String());
        }
        if (endDate != null) {
          query = query.lte('occurred_at', endDate.toUtc().toIso8601String());
        }
        if (type != null) {
          query = query.eq('type', type);
        }
        if (categoryId != null) {
          query = query.eq('category_id', categoryId);
        }
        if (accountId != null) {
          query = query.eq('account_id', accountId);
        }
        if (searchQuery != null && searchQuery.trim().isNotEmpty) {
          query = query.ilike('description', '%${searchQuery.trim()}%');
        }

        query = query.order('occurred_at', ascending: false);

        if (limit != null) {
          final start = offset ?? 0;
          query = query.range(start, start + limit - 1);
        }

        final res = await query;
        items = (res as List).map((row) {
          final map = Map<String, dynamic>.from(row as Map);
          if (map['categories'] != null) {
            final cat = map['categories'] as Map;
            map['category_name'] = cat['name'];
            map['category_icon_key'] = cat['icon_key'];
            map['category_color_hex'] = cat['color_key'];
          }
          if (map['accounts'] != null) {
            final acc = map['accounts'] as Map;
            map['account_name'] = acc['name'];
          }
          return TransactionItem.fromMap(map);
        }).toList();
      } catch (e) {
        debugPrint('Error querying Supabase transactions: $e');
        items = await _loadLocalFiltered(
          startDate: startDate,
          endDate: endDate,
          type: type,
          categoryId: categoryId,
          accountId: accountId,
          searchQuery: searchQuery,
          limit: limit,
          offset: offset,
        );
      }
    } else {
      items = await _loadLocalFiltered(
        startDate: startDate,
        endDate: endDate,
        type: type,
        categoryId: categoryId,
        accountId: accountId,
        searchQuery: searchQuery,
        limit: limit,
        offset: offset,
      );
    }

    return items;
  }

  @override
  Future<TransactionItem?> getTransactionById(String id) async {
    final list = await _loadAllLocal();
    final matches = list.where((t) => t.id == id && !t.isDeleted);
    return matches.isNotEmpty ? matches.first : null;
  }

  @override
  Future<void> addTransaction(TransactionItem transaction) async {
    if (transaction.amount <= 0) {
      throw const FormatException('Amount must be greater than zero');
    }

    if (SupabaseConfig.isConfigured) {
      try {
        final payload = transaction.toMap();
        payload.remove('category_name');
        payload.remove('category_icon_key');
        payload.remove('category_color_hex');
        payload.remove('account_name');
        await Supabase.instance.client.from('transactions').insert(payload);
      } catch (e) {
        debugPrint('Supabase insert failed, caching locally: $e');
      }
    }

    final local = await _loadAllLocal();
    local.insert(0, transaction);
    await _saveAllLocal(local);
  }

  @override
  Future<void> updateTransaction(TransactionItem transaction) async {
    if (transaction.amount <= 0) {
      throw const FormatException('Amount must be greater than zero');
    }

    if (SupabaseConfig.isConfigured) {
      try {
        final payload = transaction.toMap();
        payload.remove('category_name');
        payload.remove('category_icon_key');
        payload.remove('category_color_hex');
        payload.remove('account_name');
        payload['updated_at'] = DateTime.now().toUtc().toIso8601String();
        await Supabase.instance.client
            .from('transactions')
            .update(payload)
            .eq('id', transaction.id);
      } catch (e) {
        debugPrint('Supabase update failed: $e');
      }
    }

    final local = await _loadAllLocal();
    final idx = local.indexWhere((t) => t.id == transaction.id);
    if (idx != -1) {
      local[idx] = transaction.copyWith(updatedAt: DateTime.now().toUtc());
      await _saveAllLocal(local);
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    if (SupabaseConfig.isConfigured) {
      try {
        // Soft delete per DATABASE.md
        await Supabase.instance.client
            .from('transactions')
            .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
            .eq('id', id);
      } catch (e) {
        debugPrint('Supabase delete failed: $e');
      }
    }

    final local = await _loadAllLocal();
    final idx = local.indexWhere((t) => t.id == id);
    if (idx != -1) {
      local[idx] = local[idx].copyWith(deletedAt: DateTime.now().toUtc());
      await _saveAllLocal(local);
    }
  }

  @override
  Future<FinancialTotals> calculateTotals({DateTime? startDate, DateTime? endDate}) async {
    final list = await getTransactions(startDate: startDate, endDate: endDate);

    double income = 0.0;
    double expense = 0.0;

    for (final t in list) {
      if (t.isDeleted) continue;
      // Per sections/08_ACCOUNTS_WALLETS.md and DATABASE.md:
      // Transfers must never be counted as income or expense!
      if (t.type == 'income') {
        income += t.amount;
      } else if (t.type == 'expense') {
        expense += t.amount;
      }
    }

    return FinancialTotals(
      totalIncome: double.parse(income.toStringAsFixed(2)),
      totalExpense: double.parse(expense.toStringAsFixed(2)),
      netBalance: double.parse((income - expense).toStringAsFixed(2)),
    );
  }

  Future<List<TransactionItem>> _loadLocalFiltered({
    DateTime? startDate,
    DateTime? endDate,
    String? type,
    String? categoryId,
    String? accountId,
    String? searchQuery,
    int? limit,
    int? offset,
  }) async {
    var items = await _loadAllLocal();
    items = items.where((t) => !t.isDeleted).toList();

    if (startDate != null) {
      items = items.where((t) => t.occurredAt.isAfter(startDate) || t.occurredAt.isAtSameMomentAs(startDate)).toList();
    }
    if (endDate != null) {
      items = items.where((t) => t.occurredAt.isBefore(endDate) || t.occurredAt.isAtSameMomentAs(endDate)).toList();
    }
    if (type != null) {
      items = items.where((t) => t.type == type).toList();
    }
    if (categoryId != null) {
      items = items.where((t) => t.categoryId == categoryId).toList();
    }
    if (accountId != null) {
      items = items.where((t) => t.accountId == accountId).toList();
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      items = items.where((t) =>
          t.description.toLowerCase().contains(q) ||
          (t.merchant?.toLowerCase().contains(q) ?? false) ||
          (t.categoryName?.toLowerCase().contains(q) ?? false)).toList();
    }

    items.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    final start = offset ?? 0;
    if (start >= items.length) return [];
    if (limit != null) {
      return items.skip(start).take(limit).toList();
    }
    return items.skip(start).toList();
  }

  Future<List<TransactionItem>> _loadAllLocal() async {
    final raw = _prefs.getString(_kTransactionsKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => TransactionItem.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAllLocal(List<TransactionItem> list) async {
    final raw = jsonEncode(list.map((t) => t.toMap()).toList());
    await _prefs.setString(_kTransactionsKey, raw);
  }
}
