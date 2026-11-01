import 'package:flutter/material.dart';
import '../formatting/money_formatter.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Reusable Budget Progress Bar adhering to components/PROGRESS_BUDGET.md
class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({
    super.key,
    required this.title,
    required this.spentAmount,
    required this.budgetLimit,
    this.currency = 'USD',
    this.subtitle,
  });

  final String title;
  final double spentAmount;
  final double budgetLimit;
  final String currency;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final ratio = budgetLimit > 0 ? spentAmount / budgetLimit : 0.0;
    final percentage = (ratio * 100).round();
    final clampedRatio = ratio.clamp(0.0, 1.0);

    final remaining = budgetLimit - spentAmount;
    final isExceeded = spentAmount > budgetLimit;
    final isApproaching = !isExceeded && ratio >= 0.75;

    Color progressColor;
    String statusText;
    if (isExceeded) {
      progressColor = colors.negative;
      final overAmount = spentAmount - budgetLimit;
      statusText = '${MoneyFormatter.format(overAmount, currency: currency)} over budget';
    } else if (isApproaching) {
      progressColor = colors.supportYellow;
      statusText = '${MoneyFormatter.format(remaining, currency: currency)} left (approaching limit)';
    } else {
      progressColor = colors.positive;
      statusText = '${MoneyFormatter.format(remaining, currency: currency)} left';
    }

    final spentFormatted = MoneyFormatter.format(spentAmount, currency: currency);
    final limitFormatted = MoneyFormatter.format(budgetLimit, currency: currency);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title & Spent / Limit numbers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '$spentFormatted / $limitFormatted',
                  style: AppTypography.tabularFigures(
                    textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // 8dp Track with rounded ends
        Semantics(
          label: '$title budget: $percentage percent used. $statusText',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: LinearProgressIndicator(
                value: clampedRatio,
                backgroundColor: colors.border,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Status text & Percentage label
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                statusText,
                style: textTheme.labelSmall?.copyWith(
                  color: isExceeded ? colors.negative : colors.inkMuted,
                  fontWeight: isExceeded ? FontWeight.w600 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$percentage%',
              style: AppTypography.tabularFigures(
                textTheme.labelSmall!.copyWith(
                  color: colors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

