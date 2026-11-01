import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Reusable filter chip adhering to components/CHIPS_FILTERS.md
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      selected: isSelected,
      button: true,
      label: 'Filter $label',
      child: Material(
        color: isSelected ? colors.accentSoft : colors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => onSelected(!isSelected),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? colors.accent : colors.border,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  icon!,
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: isSelected ? colors.accent : colors.ink,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Filter Bar Header showing active count and Clear All button
class FilterBarHeader extends StatelessWidget {
  const FilterBarHeader({
    super.key,
    required this.activeCount,
    required this.onClearAll,
  });

  final int activeCount;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    if (activeCount == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$activeCount active ${activeCount == 1 ? "filter" : "filters"}',
            style: textTheme.labelSmall?.copyWith(
              color: colors.inkMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          GestureDetector(
            onTap: onClearAll,
            child: Text(
              'Clear all',
              style: textTheme.labelSmall?.copyWith(
                color: colors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

