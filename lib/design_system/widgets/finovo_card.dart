import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// Standard Finovo surface container with a 1px hairline border and optional
/// subtle multi-hue ambient corner glow (matching the Donut chart card).
class FinovoCard extends StatelessWidget {
  const FinovoCard({
    super.key,
    required this.child,
    this.padding = FinovoSpacing.cardPadding,
    this.borderRadius = FinovoRadii.lgAll,
    this.backgroundColor,
    this.borderColor,
    this.ambientGlow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool ambientGlow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final bg = backgroundColor ?? colors.surface;
    final border = borderColor ?? colors.border;

    Widget content = Padding(padding: padding, child: child);

    if (ambientGlow) {
      content = RepaintBoundary(
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.95, 0.95),
                      radius: 1.05,
                      colors: [
                        FinovoColors.catGroceries.withValues(
                          alpha: colors.isDark ? 0.14 : 0.12,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.95, -0.95),
                      radius: 0.95,
                      colors: [
                        FinovoColors.catTransport.withValues(
                          alpha: colors.isDark ? 0.14 : 0.12,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.95, 0.95),
                      radius: 0.85,
                      colors: [
                        FinovoColors.catEntertainment.withValues(
                          alpha: colors.isDark ? 0.12 : 0.10,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            content,
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: Material(
        color: bg,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(color: border),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
