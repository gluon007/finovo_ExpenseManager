import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'finovo_card.dart';

/// Animated linear budget progress bar that shifts to red when exceeding 100%.
class FinovoBudgetProgressBar extends StatelessWidget {
  const FinovoBudgetProgressBar({
    super.key,
    required this.progress,
    this.height = 8,
    this.color,
  });

  /// Ratio from `0.0` upward; values above `1.0` render full-width in warning red.
  final double progress;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final clamped = progress.clamp(0.0, 1.0);
    final isOver = progress > 1.0;
    final barColor = isOver ? colors.red : (color ?? colors.primaryGreen);

    return ClipRRect(
      borderRadius: FinovoRadii.pillAll,
      child: Container(
        height: height,
        width: double.infinity,
        color: colors.elevated,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: FinovoDurations.normal,
                curve: FinovoDurations.standard,
                width: constraints.maxWidth * clamped,
                height: height,
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: FinovoRadii.pillAll,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Summary card matching Figma `Budget Set Dark` / `Budget Set light`.
class FinovoBudgetSummaryCard extends StatelessWidget {
  const FinovoBudgetSummaryCard({
    super.key,
    required this.title,
    required this.spentText,
    required this.limitText,
    required this.progress,
    this.onEdit,
  });

  final String title;
  final String spentText;
  final String limitText;
  final double progress;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final isOver = progress > 1.0;

    return FinovoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: FinovoTypography.labelM.copyWith(
                    color: colors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onEdit != null) ...[
                const SizedBox(width: FinovoSpacing.xs),
                InkWell(
                  onTap: onEdit,
                  borderRadius: FinovoRadii.smAll,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: FinovoSpacing.xs),
          Text(
            spentText,
            style: FinovoTypography.heading2.copyWith(
              color: isOver ? colors.red : colors.primaryGreen,
            ),
          ),
          const SizedBox(height: FinovoSpacing.xxs),
          Text(
            'of $limitText',
            style: FinovoTypography.bodyS.copyWith(
              color: colors.textSecondary,
              fontFeatures: FinovoTypography.tabularFigures,
            ),
          ),
          const SizedBox(height: FinovoSpacing.sm),
          FinovoBudgetProgressBar(progress: progress),
        ],
      ),
    );
  }
}
