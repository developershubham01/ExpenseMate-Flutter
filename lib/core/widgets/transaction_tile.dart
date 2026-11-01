import 'package:flutter/material.dart';
import '../formatting/date_formatter.dart';
import '../formatting/money_formatter.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'category_avatar.dart';

/// Reusable Transaction Tile adhering to components/TRANSACTION_TILE.md
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.title,
    required this.categoryName,
    required this.amount,
    required this.type, // 'income' | 'expense' | 'transfer'
    required this.occurredAt,
    this.currency = 'USD',
    this.categoryIconKey,
    this.categoryColorHex,
    this.accountName,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final String title;
  final String categoryName;
  final double amount;
  final String type;
  final DateTime occurredAt;
  final String currency;
  final String? categoryIconKey;
  final String? categoryColorHex;
  final String? accountName;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    Color amountColor;
    String signedAmount;
    String typeLabel;

    if (type == 'income') {
      amountColor = colors.positive;
      signedAmount = MoneyFormatter.formatSigned(amount, type: 'income', currency: currency);
      typeLabel = 'Income';
    } else if (type == 'expense') {
      amountColor = colors.negative;
      signedAmount = MoneyFormatter.formatSigned(amount, type: 'expense', currency: currency);
      typeLabel = 'Expense';
    } else {
      amountColor = colors.ink;
      signedAmount = MoneyFormatter.format(amount, currency: currency);
      typeLabel = 'Transfer';
    }

    final dateStr = DateFormatter.formatDate(occurredAt);
    final subtitleParts = [categoryName];
    if (accountName != null && accountName!.isNotEmpty) {
      subtitleParts.add(accountName!);
    }
    subtitleParts.add(dateStr);

    final semanticDescription =
        '$typeLabel of $signedAmount for $title in $categoryName on $dateStr';

    return Semantics(
      label: semanticDescription,
      button: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Leading Category Avatar
                CategoryAvatar(
                  name: categoryName,
                  iconKey: categoryIconKey,
                  colorHex: categoryColorHex,
                  size: 44,
                  iconSize: 22,
                ),
                const SizedBox(width: 14),
                // Title and category subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.isNotEmpty ? title : categoryName,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitleParts.join(' • '),
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.inkMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Trailing signed amount
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          signedAmount,
                          style: AppTypography.tabularFigures(
                            textTheme.bodyLarge!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: amountColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        typeLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.inkMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onEdit != null || onDelete != null) ...[
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, size: 20, color: colors.inkMuted),
                    tooltip: 'More actions',
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: colors.border),
                    ),
                    color: colors.surface,
                    onSelected: (val) {
                      if (val == 'edit') onEdit?.call();
                      if (val == 'delete') onDelete?.call();
                    },
                    itemBuilder: (context) => [
                      if (onEdit != null)
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18, color: colors.ink),
                              const SizedBox(width: 8),
                              const Text('Edit'),
                            ],
                          ),
                        ),
                      if (onDelete != null)
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, size: 18, color: colors.negative),
                              const SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: colors.negative)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

