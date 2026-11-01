import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Reusable Category Avatar and Icon adhering to components/AVATAR_ICON_CATEGORY.md
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({
    super.key,
    required this.name,
    this.iconKey,
    this.colorHex,
    this.size = 40,
    this.iconSize = 20,
  });

  final String name;
  final String? iconKey;
  final String? colorHex;
  final double size;
  final double iconSize;

  static final Map<String, IconData> iconMap = {
    'restaurant': Icons.restaurant_rounded,
    'shopping_cart': Icons.shopping_cart_rounded,
    'directions_car': Icons.directions_car_rounded,
    'home': Icons.home_rounded,
    'bolt': Icons.bolt_rounded,
    'shopping_bag': Icons.shopping_bag_rounded,
    'medical_services': Icons.medical_services_rounded,
    'school': Icons.school_rounded,
    'movie': Icons.movie_rounded,
    'flight': Icons.flight_rounded,
    'spa': Icons.spa_rounded,
    'more_horiz': Icons.more_horiz_rounded,
    'payments': Icons.payments_rounded,
    'work': Icons.work_rounded,
    'store': Icons.store_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'savings': Icons.savings_rounded,
    'account_balance_wallet': Icons.account_balance_wallet_rounded,
    'swap_horiz': Icons.swap_horiz_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    Color baseColor;
    if (colorHex != null && colorHex!.startsWith('#')) {
      try {
        final hex = colorHex!.replaceAll('#', '');
        baseColor = Color(int.parse('FF$hex', radix: 16));
      } catch (_) {
        baseColor = colors.accent;
      }
    } else {
      baseColor = colors.accent;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? baseColor.withValues(alpha: 0.2)
        : baseColor.withValues(alpha: 0.14);
    final foregroundColor = isDark
        ? baseColor.withValues(alpha: 0.9)
        : baseColor;

    final iconData = iconKey != null ? iconMap[iconKey] : null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(size * 0.35),
      ),
      child: Center(
        child: iconData != null
            ? Icon(
                iconData,
                color: foregroundColor,
                size: iconSize,
              )
            : Text(
                name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.42,
                ),
              ),
      ),
    );
  }
}
