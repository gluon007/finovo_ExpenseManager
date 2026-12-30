import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Segmented control used for Expense/Income toggles (43px height) and
/// frequency selection groups (39px height: Daily/Weekly/Monthly/Yearly).
class FinovoSegmentedControl<T> extends StatelessWidget {
  const FinovoSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    required this.labelBuilder,
    this.height = FinovoSizes.segmentedHeight,
    this.gap = FinovoSpacing.xs,
    this.activeColorBuilder,
  });

  final List<T> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T item) labelBuilder;
  final double height;
  final double gap;
  final Color Function(T item, FinovoColors colors)? activeColorBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(
            child: _SegmentItem(
              label: labelBuilder(items[i]),
              isSelected: items[i] == selected,
              height: height,
              activeColor: activeColorBuilder?.call(items[i], colors) ??
                  colors.textPrimary,
              onTap: () => onChanged(items[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.isSelected,
    required this.height,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final double height;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final selectedBg = activeColor;
    final selectedFg =
        selectedBg.computeLuminance() > 0.5 ? const Color(0xFF0F172A) : Colors.white;

    return Material(
      color: isSelected ? selectedBg : colors.elevated,
      borderRadius: FinovoRadii.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: FinovoRadii.mdAll,
        child: AnimatedContainer(
          duration: FinovoDurations.fast,
          curve: FinovoDurations.standard,
          height: height,
          decoration: BoxDecoration(
            borderRadius: FinovoRadii.mdAll,
            border: Border.all(
              color: isSelected ? selectedBg : colors.border,
            ),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: FinovoSpacing.xs),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FinovoTypography.button.copyWith(
              color: isSelected ? selectedFg : colors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
