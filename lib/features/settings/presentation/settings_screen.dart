import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/responsive_container.dart';
import '../../auth/presentation/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const List<String> supportedCurrencies = [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'JPY',
    'CAD',
    'AUD',
  ];

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out from ExpenseMate?',
      confirmLabel: 'Sign out',
    );

    if (confirmed && context.mounted) {
      await ref.read(authControllerProvider.notifier).signOut();
      if (context.mounted) {
        context.go('/auth/login');
      }
    }
  }

  Future<void> _handleDeleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Delete Account',
      message:
          'This will permanently delete your account and all associated transactions, accounts, and budgets. This action cannot be undone.',
      confirmLabel: 'Delete Account',
      isDestructive: true,
    );

    if (confirmed && context.mounted) {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      if (context.mounted) {
        AppSnackBar.showSuccess(context, message: 'Account deleted');
        context.go('/auth/login');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final user = ref.watch(authControllerProvider).value;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: const AppTopBar(
        title: 'Settings',
        showBackButton: true,
      ),
      body: ResponsiveContainer(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // User Profile Card
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colors.accentSoft,
                    child: Text(
                      user?.displayName.isNotEmpty == true
                          ? user!.displayName.substring(0, 1).toUpperCase()
                          : 'U',
                      style: TextStyle(
                        color: colors.accent,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName.isNotEmpty == true ? user!.displayName : 'Guest User',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email.isNotEmpty == true ? user!.email : 'Offline session',
                          style: textTheme.bodySmall?.copyWith(color: colors.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Preferences
            Text(
              'Preferences',
              style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: colors.ink),
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  // Currency Setting
                  ListTile(
                    leading: Icon(Icons.currency_exchange_rounded, color: colors.accent),
                    title: const Text('Currency'),
                    subtitle: Text(user?.preferredCurrency ?? 'USD'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      _showCurrencyPicker(context, ref, user?.preferredCurrency ?? 'USD');
                    },
                  ),
                  const Divider(height: 1),
                  // Theme Mode Setting
                  ListTile(
                    leading: Icon(Icons.palette_outlined, color: colors.accent),
                    title: const Text('Theme'),
                    subtitle: Text(
                      themeMode == ThemeMode.system
                          ? 'System default'
                          : (themeMode == ThemeMode.dark ? 'Dark mode' : 'Light mode'),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      _showThemePicker(context, ref, themeMode);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Management shortcuts
            Text(
              'Data & Management',
              style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: colors.ink),
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.account_balance_rounded, color: colors.ink),
                    title: const Text('Accounts & Wallets'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/accounts'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.category_rounded, color: colors.ink),
                    title: const Text('Manage Categories'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/categories'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.flag_rounded, color: colors.ink),
                    title: const Text('Savings Goals'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/goals'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Privacy & Security Disclosure
            Text(
              'Privacy & Security',
              style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: colors.ink),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.shield_outlined, color: colors.positive, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Privacy-First Architecture',
                        style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ExpenseMate does not aggregate bank credentials, read SMS messages, or track location. Permissions are requested strictly just-in-time when you tap a feature.',
                    style: textTheme.bodySmall?.copyWith(color: colors.inkMuted, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Sign out & Delete Account Buttons
            AppButton(
              label: 'Sign out',
              variant: AppButtonVariant.secondary,
              onPressed: () => _handleSignOut(context, ref),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Delete account',
              variant: AppButtonVariant.destructive,
              onPressed: () => _handleDeleteAccount(context, ref),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
  }

  void _showCurrencyPicker(BuildContext context, WidgetRef ref, String currentCurrency) {
    AppBottomSheet.show(
      context: context,
      title: 'Select Currency',
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: supportedCurrencies.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final c = supportedCurrencies[index];
          final isSelected = c == currentCurrency;
          return ListTile(
            title: Text(c, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: isSelected ? Icon(Icons.check_rounded, color: context.appColors.accent) : null,
            onTap: () async {
              final user = ref.read(authControllerProvider).value;
              await ref.read(authControllerProvider.notifier).updateProfile(
                    displayName: user?.displayName ?? 'User',
                    preferredCurrency: c,
                  );
              if (context.mounted) Navigator.of(context).pop();
            },
          );
        },
      ),
    );
  }

  void _showThemePicker(BuildContext context, WidgetRef ref, ThemeMode currentMode) {
    AppBottomSheet.show(
      context: context,
      title: 'Choose Theme',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('System default'),
            trailing: currentMode == ThemeMode.system
                ? Icon(Icons.check_rounded, color: context.appColors.accent)
                : null,
            onTap: () {
              ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
              Navigator.of(context).pop();
            },
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Light mode'),
            trailing: currentMode == ThemeMode.light
                ? Icon(Icons.check_rounded, color: context.appColors.accent)
                : null,
            onTap: () {
              ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
              Navigator.of(context).pop();
            },
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Dark mode'),
            trailing: currentMode == ThemeMode.dark
                ? Icon(Icons.check_rounded, color: context.appColors.accent)
                : null,
            onTap: () {
              ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
