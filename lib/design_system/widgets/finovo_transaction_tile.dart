import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'finovo_card.dart';
import 'finovo_category_tile.dart';

/// Single transaction list row matching the Finovo History screen.
class FinovoTransactionTile extends StatelessWidget {
  const FinovoTransactionTile({
    super.key,
    required this.title,
    required this.dateLabel,
    required this.amountText,
    required this.isIncome,
    required this.icon,
    required this.categoryColor,
    this.onTap,
  });

  final String title;
  final String dateLabel;
  final String amountText;
  final bool isIncome;
  final IconData icon;
  final Color categoryColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final amountColor = isIncome ? colors.primaryGreen : colors.red;
    final prefix = isIncome ? '+' : '-';

    return InkWell(
      onTap: onTap,
      borderRadius: FinovoRadii.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FinovoSpacing.md,
          vertical: FinovoSpacing.sm,
        ),
        child: Row(
          children: [
            FinovoCategoryBadge(
              icon: icon,
              color: categoryColor,
              size: FinovoSizes.iconBoxMd,
              softBackground: true,
            ),
            const SizedBox(width: FinovoSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FinovoTypography.bodyM.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateLabel,
                    style: FinovoTypography.labelS.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: FinovoSpacing.xs),
            Text(
              '$prefix$amountText',
              style: FinovoTypography.amount.copyWith(
                color: amountColor,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Collapsible month section grouping multiple [FinovoTransactionTile] entries.
class FinovoTransactionGroup extends StatefulWidget {
  const FinovoTransactionGroup({
    super.key,
    required this.monthLabel,
    required this.totalLabel,
    required this.isNegativeTotal,
    required this.children,
    this.initiallyExpanded = true,
  });

  final String monthLabel;
  final String totalLabel;
  final bool isNegativeTotal;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  State<FinovoTransactionGroup> createState() => _FinovoTransactionGroupState();
}

class _FinovoTransactionGroupState extends State<FinovoTransactionGroup> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final totalColor =
        widget.isNegativeTotal ? colors.red : colors.primaryGreen;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: FinovoRadii.smAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FinovoSpacing.xxs,
              vertical: FinovoSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.monthLabel,
                    style: FinovoTypography.heading5.copyWith(
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: FinovoSpacing.xs),
                Text(
                  widget.totalLabel,
                  style: FinovoTypography.amount.copyWith(
                    color: totalColor,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: FinovoSpacing.xxs),
                AnimatedRotation(
                  duration: FinovoDurations.fast,
                  turns: _expanded ? 0.5 : 0.0,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: FinovoDurations.fast,
          crossFadeState:
              _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Padding(
            padding: const EdgeInsets.only(top: FinovoSpacing.xxs),
            child: FinovoCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < widget.children.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: FinovoSpacing.md + FinovoSizes.iconBoxMd + FinovoSpacing.sm,
                        color: colors.border,
                      ),
                    widget.children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
