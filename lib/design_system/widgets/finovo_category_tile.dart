import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Rounded square category icon badge (`30px` on dashboard rows, `40px` on settings/history).
class FinovoCategoryBadge extends StatelessWidget {
  const FinovoCategoryBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = FinovoSizes.iconBoxSm,
    this.softBackground = false,
  });

  final IconData icon;
  final Color color;
  final double size;
  final bool softBackground;

  @override
  Widget build(BuildContext context) {
    final bg = softBackground ? color.withValues(alpha: 0.16) : color;
    final fg = softBackground ? color : Colors.white;
    final radius = BorderRadius.circular(size * 0.30);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: radius),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.54, color: fg),
    );
  }
}

/// Selectable 86×85 category grid tile used in Add Transaction / Add Budget modals.
class FinovoCategoryTile extends StatelessWidget {
  const FinovoCategoryTile({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final bg = isSelected ? colors.greenSoftBg : colors.elevated;
    final border = isSelected ? colors.primaryGreen : colors.border;
    final fg = isSelected ? colors.primaryGreen : colors.textPrimary;

    return Material(
      color: bg,
      borderRadius: FinovoRadii.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: FinovoRadii.mdAll,
        child: AnimatedContainer(
          duration: FinovoDurations.fast,
          curve: FinovoDurations.standard,
          padding: const EdgeInsets.symmetric(
            horizontal: FinovoSpacing.xxs,
            vertical: FinovoSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: FinovoRadii.mdAll,
            border: Border.all(
              color: border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24,
                color: isSelected ? colors.primaryGreen : color,
              ),
              const SizedBox(height: FinovoSpacing.xxs + 2),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: FinovoTypography.labelS.copyWith(
                  color: fg,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Spending breakdown row matching the Dashboard list (`Icon + Name · Amount + %`).
class FinovoCategoryRow extends StatelessWidget {
  const FinovoCategoryRow({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.amountText,
    required this.percentText,
    this.isHighlighted = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String amountText;
  final String percentText;
  final bool isHighlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;

    return InkWell(
      onTap: onTap,
      borderRadius: FinovoRadii.smAll,
      child: AnimatedContainer(
        duration: FinovoDurations.fast,
        padding: const EdgeInsets.symmetric(
          horizontal: FinovoSpacing.xs,
          vertical: FinovoSpacing.xxs + 2,
        ),
        decoration: BoxDecoration(
          color: isHighlighted ? colors.elevated : Colors.transparent,
          borderRadius: FinovoRadii.smAll,
        ),
        child: Row(
          children: [
            FinovoCategoryBadge(icon: icon, color: color),
            const SizedBox(width: FinovoSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: FinovoTypography.bodyM.copyWith(
                  color: colors.textPrimary,
                  fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w400,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              amountText,
              style: FinovoTypography.amount.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: FinovoSpacing.sm),
            SizedBox(
              width: 36,
              child: Text(
                percentText,
                textAlign: TextAlign.end,
                style: FinovoTypography.labelS.copyWith(
                  color: colors.textSecondary,
                  fontFeatures: FinovoTypography.tabularFigures,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
