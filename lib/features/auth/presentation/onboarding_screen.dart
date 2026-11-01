import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/responsive_container.dart';
import 'auth_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<_OnboardingPageData> _pages = const [
    _OnboardingPageData(
      icon: Icons.account_balance_wallet_rounded,
      title: 'Take control of your money',
      description:
          'ExpenseMate provides clear insights into your daily spending without the clutter, tracking, or invasive ads.',
    ),
    _OnboardingPageData(
      icon: Icons.flash_on_rounded,
      title: 'Fast & effortless entry',
      description:
          'Log transactions in seconds. Categorize with clean visual cues and stay on top of your cash flow anywhere.',
    ),
    _OnboardingPageData(
      icon: Icons.pie_chart_outline_rounded,
      title: 'Plan realistic budgets',
      description:
          'Set proactive limits for categories and track your spending progress before you exceed your target.',
    ),
    _OnboardingPageData(
      icon: Icons.security_rounded,
      title: 'Privacy first, always',
      description:
          'Your financial data is yours. We only request permissions when you tap a feature, and never sell your personal data.',
    ),
  ];

  Future<void> _onFinish() async {
    await ref.read(authControllerProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go('/auth/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isLastPage = _currentIndex == _pages.length - 1;

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: colors.canvas,
        elevation: 0,
        actions: [
          if (!isLastPage)
            TextButton(
              onPressed: _onFinish,
              child: Text(
                'Skip',
                style: TextStyle(
                  color: colors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 520,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Soft pastel icon container
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: colors.accentSoft,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(
                            item.icon,
                            size: 48,
                            color: colors.accent,
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: textTheme.displayLarge?.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.inkMuted,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              // Page Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentIndex == index ? colors.accent : colors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Action Buttons
              AppButton(
                label: isLastPage ? 'Get started' : 'Continue',
                onPressed: () {
                  if (isLastPage) {
                    _onFinish();
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Already have an account? Sign in',
                variant: AppButtonVariant.text,
                onPressed: _onFinish,
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

