import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

enum FinovoButtonVariant { primary, secondary, outline, danger, dangerSoft }

/// Shared button component matching the 44px CTA buttons in Finovo Version 1.
class FinovoButton extends StatelessWidget {
  const FinovoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = FinovoButtonVariant.primary,
    this.icon,
    this.expand = false,
    this.height = FinovoSizes.buttonHeight,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final FinovoButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final double height;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final enabled = onPressed != null && !isLoading;

    final (bg, fg, border) = switch (variant) {
      FinovoButtonVariant.primary => (
        colors.primaryGreen,
        colors.onAccent,
        colors.primaryGreen,
      ),
      FinovoButtonVariant.secondary => (
        colors.elevated,
        colors.textPrimary,
        colors.border,
      ),
      FinovoButtonVariant.outline => (
        Colors.transparent,
        colors.textPrimary,
        colors.border,
      ),
      FinovoButtonVariant.danger => (
        colors.red,
        colors.onAccent,
        colors.red,
      ),
      FinovoButtonVariant.dangerSoft => (
        colors.redSoftBg,
        colors.red,
        colors.red.withValues(alpha: 0.25),
      ),
    };

    final child = isLoading
        ? SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: FinovoSpacing.xs),
              ],
              Text(
                label,
                style: FinovoTypography.button.copyWith(color: fg),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Material(
        color: bg,
        borderRadius: FinovoRadii.mdAll,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: FinovoRadii.mdAll,
          child: Container(
            height: height,
            width: expand ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: FinovoSpacing.md),
            decoration: BoxDecoration(
              borderRadius: FinovoRadii.mdAll,
              border: Border.all(color: border),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Compact square/circular icon action button used in sheets and settings rows.
class FinovoIconButton extends StatelessWidget {
  const FinovoIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = FinovoSizes.closeButton,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
    this.shape = BoxShape.rectangle,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final radius = shape == BoxShape.circle ? FinovoRadii.pillAll : FinovoRadii.mdAll;

    Widget button = Material(
      color: backgroundColor ?? colors.elevated,
      borderRadius: radius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: borderColor ?? colors.border),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: size * 0.48,
            color: iconColor ?? colors.textSecondary,
          ),
        ),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
