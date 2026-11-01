import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/config/supabase_config.dart';
import '../domain/user_profile.dart';

const _kLocalAuthUserKey = 'expense_mate_auth_user';
const _kOnboardingCompletedKey = 'expense_mate_onboarding_completed';

abstract class AuthRepository {
  Future<UserProfile?> getCurrentUser();
  Future<UserProfile> signIn({required String email, required String password});
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
  });
  Future<void> signOut();
  Future<void> resetPassword({required String email});
  Future<void> updateProfile({required String displayName, required String preferredCurrency});
  Future<void> deleteAccount();
  bool isOnboardingCompleted();
  Future<void> setOnboardingCompleted();
}

class AppAuthRepository implements AuthRepository {
  AppAuthRepository(this._prefs);

  final SharedPreferences _prefs;

  @override
  bool isOnboardingCompleted() {
    return _prefs.getBool(_kOnboardingCompletedKey) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted() async {
    await _prefs.setBool(_kOnboardingCompletedKey, true);
  }

  @override
  Future<UserProfile?> getCurrentUser() async {
    if (SupabaseConfig.isConfigured) {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return null;
      try {
        final profileRes = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        if (profileRes != null) {
          return UserProfile.fromMap(profileRes);
        }
      } catch (e) {
        debugPrint('Error fetching remote profile: $e');
      }
      return UserProfile(
        id: user.id,
        email: user.email ?? '',
        displayName: user.userMetadata?['display_name'] as String? ?? 'User',
      );
    } else {
      // Local session
      final raw = _prefs.getString(_kLocalAuthUserKey);
      if (raw == null) return null;
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return UserProfile.fromMap(map);
      } catch (_) {
        return null;
      }
    }
  }

  @override
  Future<UserProfile> signIn({required String email, required String password}) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw const FormatException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const FormatException('Password must be at least 6 characters.');
    }

    if (SupabaseConfig.isConfigured) {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );
      final user = res.user;
      if (user == null) throw Exception('Unable to sign in. Please verify your credentials.');

      final profileRes = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (profileRes != null) {
        return UserProfile.fromMap(profileRes);
      }

      return UserProfile(
        id: user.id,
        email: user.email ?? cleanEmail,
        displayName: user.userMetadata?['display_name'] as String? ?? 'User',
      );
    } else {
      // Local sign-in
      final profile = UserProfile(
        id: const Uuid().v4(),
        email: cleanEmail,
        displayName: cleanEmail.split('@').first,
        createdAt: DateTime.now().toUtc(),
      );
      await _prefs.setString(_kLocalAuthUserKey, jsonEncode(profile.toMap()));
      return profile;
    }
  }

  @override
  Future<UserProfile> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cleanEmail = email.trim();
    final cleanName = displayName.trim();

    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw const FormatException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const FormatException('Password must be at least 6 characters.');
    }
    if (cleanName.isEmpty) {
      throw const FormatException('Please enter your name.');
    }

    if (SupabaseConfig.isConfigured) {
      final res = await Supabase.instance.client.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {'display_name': cleanName},
      );
      final user = res.user;
      if (user == null) throw Exception('Sign-up failed. Please try again.');

      final profile = UserProfile(
        id: user.id,
        email: cleanEmail,
        displayName: cleanName,
        createdAt: DateTime.now().toUtc(),
      );

      try {
        await Supabase.instance.client.from('profiles').upsert(profile.toMap());
      } catch (e) {
        debugPrint('Error creating profile row: $e');
      }

      return profile;
    } else {
      final profile = UserProfile(
        id: const Uuid().v4(),
        email: cleanEmail,
        displayName: cleanName,
        createdAt: DateTime.now().toUtc(),
      );
      await _prefs.setString(_kLocalAuthUserKey, jsonEncode(profile.toMap()));
      return profile;
    }
  }

  @override
  Future<void> signOut() async {
    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client.auth.signOut();
    }
    await _prefs.remove(_kLocalAuthUserKey);
  }

  @override
  Future<void> resetPassword({required String email}) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw const FormatException('Please enter a valid email address.');
    }
    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client.auth.resetPasswordForEmail(cleanEmail);
    }
    // As per SECURITY_PRIVACY.md: always return neutral success
  }

  @override
  Future<void> updateProfile({
    required String displayName,
    required String preferredCurrency,
  }) async {
    final current = await getCurrentUser();
    if (current == null) return;

    final updated = current.copyWith(
      displayName: displayName.trim(),
      preferredCurrency: preferredCurrency,
      updatedAt: DateTime.now().toUtc(),
    );

    if (SupabaseConfig.isConfigured) {
      await Supabase.instance.client.from('profiles').update({
        'display_name': updated.displayName,
        'preferred_currency': updated.preferredCurrency,
        'updated_at': updated.updatedAt?.toIso8601String(),
      }).eq('id', current.id);
    } else {
      await _prefs.setString(_kLocalAuthUserKey, jsonEncode(updated.toMap()));
    }
  }

  @override
  Future<void> deleteAccount() async {
    final current = await getCurrentUser();
    if (current == null) return;

    if (SupabaseConfig.isConfigured) {
      // In Supabase, delete profile triggers cascading delete
      try {
        await Supabase.instance.client.from('profiles').delete().eq('id', current.id);
      } catch (e) {
        debugPrint('Error deleting profile: $e');
      }
    }
    await signOut();
  }
}

