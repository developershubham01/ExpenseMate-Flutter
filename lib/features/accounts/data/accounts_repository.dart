import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/config/supabase_config.dart';
import '../domain/account_item.dart';

const _kAccountsKey = 'expense_mate_accounts';

abstract class AccountsRepository {
  Future<List<AccountItem>> getAccounts({bool includeArchived = false});
  Future<AccountItem> createAccount({
    required String name,
    required String type,
    required double openingBalance,
    required String currency,
    required String userId,
  });
  Future<void> updateAccount(AccountItem account);
  Future<void> archiveAccount(String accountId);
}

class AppAccountsRepository implements AccountsRepository {
  AppAccountsRepository(this._prefs);

  final SharedPreferences _prefs;

  static List<AccountItem> getDefaultAccounts(String userId) => [
        AccountItem(
          id: 'default_cash',
          userId: userId,
          name: 'Cash',
          type: 'cash',
          openingBalance: 0.0,
          currency: 'USD',
          createdAt: DateTime.now().toUtc(),
        ),
        AccountItem(
          id: 'default_bank',
          userId: userId,
          name: 'Main Bank',
          type: 'bank',
          openingBalance: 0.0,
          currency: 'USD',
          createdAt: DateTime.now().toUtc(),
        ),
      ];

  @override
  Future<List<AccountItem>> getAccounts({bool includeArchived = false}) async {
    List<AccountItem> items = [];

    if (SupabaseConfig.isConfigured) {
      try {
        final query = Supabase.instance.client.from('accounts').select();
        final res = await query;
        items = (res as List).map((e) => AccountItem.fromMap(e as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint('Error fetching accounts from Supabase: $e');
      }
    } else {
      final raw = _prefs.getString(_kAccountsKey);
      if (raw != null) {
        try {
          items = (jsonDecode(raw) as List)
              .map((e) => AccountItem.fromMap(e as Map<String, dynamic>))
              .toList();
        } catch (_) {}
      } else {
        // First run defaults
        items = getDefaultAccounts('local_user');
        await _saveLocal(items);
      }
    }

    if (!includeArchived) {
      items = items.where((a) => !a.isArchived).toList();
    }
    return items;
  }

  @override
  Future<AccountItem> createAccount({
    required String name,
    required String type,
    required double openingBalance,
    required String currency,
    required String userId,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw const FormatException('Account name is required');

    final account = AccountItem(
      id: const Uuid().v4(),
      userId: userId,
      name: cleanName,
      type: type,
      openingBalance: openingBalance,
      currency: currency,
      createdAt: DateTime.now().toUtc(),
    );

    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client.from('accounts').insert(account.toMap());
    } else {
      final current = await getAccounts(includeArchived: true);
      current.add(account);
      await _saveLocal(current);
    }

    return account;
  }

  @override
  Future<void> updateAccount(AccountItem account) async {
    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client
          .from('accounts')
          .update(account.toMap())
          .eq('id', account.id);
    } else {
      final current = await getAccounts(includeArchived: true);
      final index = current.indexWhere((a) => a.id == account.id);
      if (index != -1) {
        current[index] = account;
        await _saveLocal(current);
      }
    }
  }

  @override
  Future<void> archiveAccount(String accountId) async {
    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client.from('accounts').update({
        'archived_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', accountId);
    } else {
      final current = await getAccounts(includeArchived: true);
      final index = current.indexWhere((a) => a.id == accountId);
      if (index != -1) {
        current[index] = current[index].copyWith(archivedAt: DateTime.now().toUtc());
        await _saveLocal(current);
      }
    }
  }

  Future<void> _saveLocal(List<AccountItem> list) async {
    final raw = jsonEncode(list.map((a) => a.toMap()).toList());
    await _prefs.setString(_kAccountsKey, raw);
  }
}

