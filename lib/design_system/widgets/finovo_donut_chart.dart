import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'finovo_card.dart';

/// Data model for a single slice inside [FinovoDonutChartCard].
class FinovoDonutSegment {
  const FinovoDonutSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

/// Interactive spending donut chart card matching Figma `Donut Animated Dark/Light`.
///
/// Tapping any slice highlights it and updates the center readout label/value.
class FinovoDonutChartCard extends StatefulWidget {
  const FinovoDonutChartCard({
    super.key,
    required this.title,
    required this.segments,
    this.currencySymbol = '₹',
    this.actionLabel = 'View All',
    this.onActionTap,
    this.selectedIndex,
    this.onSegmentSelected,
  });

  final String title;
  final List<FinovoDonutSegment> segments;
  final String currencySymbol;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final int? selectedIndex;
  final ValueChanged<int?>? onSegmentSelected;

  @override
  State<FinovoDonutChartCard> createState() => _FinovoDonutChartCardState();
}

class _FinovoDonutChartCardState extends State<FinovoDonutChartCard> {
  int? _internalSelected;

  int? get _activeIndex => widget.selectedIndex ?? _internalSelected;

  double get _total =>
      widget.segments.fold<double>(0, (sum, s) => sum + s.value);

  void _handleTap(TapUpDetails details, double size) {
    final center = Offset(size / 2, size / 2);
    final delta = details.localPosition - center;
    final dist = delta.distance;
    final outer = size / 2;
    final inner = outer * 0.56;

    if (dist < inner || dist > outer) {
      _select(null);
      return;
    }

    var angle = math.atan2(delta.dy, delta.dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    final total = _total;
    if (total <= 0) return;

    var cursor = 0.0;
    for (var i = 0; i < widget.segments.length; i++) {
      final sweep = (widget.segments[i].value / total) * 2 * math.pi;
      if (angle >= cursor && angle < cursor + sweep) {
        _select(_activeIndex == i ? null : i);
        return;
      }
      cursor += sweep;
    }
  }

  void _select(int? index) {
    setState(() => _internalSelected = index);
    widget.onSegmentSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final total = _total;
    final activeIdx = _activeIndex;
    final activeSegment = (activeIdx != null && activeIdx < widget.segments.length)
        ? widget.segments[activeIdx]
        : null;

    final centerCaption = activeSegment?.label ?? 'Total Spent';
    final centerValue = activeSegment?.value ?? total;
    final centerFormatted =
        '${widget.currencySymbol}${centerValue.round()}';

    const chartSize = 188.0;

    return FinovoCard(
      ambientGlow: true,
      padding: const EdgeInsets.all(FinovoSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: FinovoTypography.heading5.copyWith(
                    color: colors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.actionLabel != null) ...[
                const SizedBox(width: FinovoSpacing.sm),
                GestureDetector(
                  onTap: widget.onActionTap,
                  child: Text(
                    widget.actionLabel!,
                    style: FinovoTypography.labelM.copyWith(
                      color: colors.primaryGreen,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: FinovoSpacing.md),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: FinovoDurations.slow,
            curve: FinovoDurations.emphasized,
            builder: (context, t, _) {
              return GestureDetector(
                onTapUp: (details) => _handleTap(details, chartSize),
                child: SizedBox.square(
                  dimension: chartSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          size: const Size.square(chartSize),
                          painter: _DonutPainter(
                            segments: widget.segments,
                            selectedIndex: activeIdx,
                            reveal: t,
                            trackColor: colors.elevated,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            centerCaption,
                            style: FinovoTypography.labelS.copyWith(
                              color: activeSegment?.color ??
                                  colors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            centerFormatted,
                            style: FinovoTypography.heading3.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontFeatures: FinovoTypography.tabularFigures,
                            ),
                          ),
                          if (activeSegment != null && total > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${((activeSegment.value / total) * 100).round()}%',
                              style: FinovoTypography.labelS.copyWith(
                                color: colors.textSecondary,
                                fontFeatures: FinovoTypography.tabularFigures,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: FinovoSpacing.xs),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.segments,
    required this.selectedIndex,
    required this.reveal,
    required this.trackColor,
  });

  final List<FinovoDonutSegment> segments;
  final int? selectedIndex;
  final double reveal;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const baseStroke = 26.0;
    const activeStroke = 31.0;
    final radius = (size.width - activeStroke) / 2;
    final total = segments.fold<double>(0, (sum, s) => sum + s.value);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = baseStroke
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    const gapPx = 3.5;

    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final rawSweep = (seg.value / total) * 2 * math.pi * reveal;
      final isSelected = selectedIndex == i;
      final dimmed = selectedIndex != null && !isSelected;

      final strokeWidth = isSelected ? activeStroke : baseStroke;
      final innerR = radius - strokeWidth / 2;
      final outerR = radius + strokeWidth / 2;

      final gapAngle = gapPx / radius;
      final sweep = math.max(0.0, rawSweep - gapAngle);

      if (sweep > 0.005) {
        final a0 = startAngle + gapAngle / 2;
        final a1 = a0 + sweep;
        final path = _buildRoundedArcSector(
          center: center,
          innerR: innerR,
          outerR: outerR,
          startAngle: a0,
          endAngle: a1,
          cornerRadius: 6.5,
        );
        final paint = Paint()
          ..style = PaintingStyle.fill
          ..isAntiAlias = true
          ..color = dimmed ? seg.color.withValues(alpha: 0.35) : seg.color;
        canvas.drawPath(path, paint);
      }

      startAngle += rawSweep;
    }
  }

  /// Builds an annular sector with soft rounded corners on both inner & outer
  /// arcs, clamping the corner radius automatically for narrow slices.
  Path _buildRoundedArcSector({
    required Offset center,
    required double innerR,
    required double outerR,
    required double startAngle,
    required double endAngle,
    required double cornerRadius,
  }) {
    final sweep = endAngle - startAngle;
    final thickness = outerR - innerR;
    final maxRByThickness = thickness / 2.2;
    final maxRByInnerArc = (sweep * innerR) / 2.4;
    final maxRByOuterArc = (sweep * outerR) / 2.4;
    final r = math.min(
      cornerRadius,
      math.min(maxRByThickness, math.min(maxRByInnerArc, maxRByOuterArc)),
    );

    Offset pt(double rad, double angle) => Offset(
      center.dx + rad * math.cos(angle),
      center.dy + rad * math.sin(angle),
    );

    // Corner angular offsets along inner & outer arcs.
    final outerDelta = r / outerR;
    final innerDelta = r / innerR;

    final pOuterStartCtrl = pt(outerR, startAngle);
    final pOuterStart = pt(outerR, startAngle + outerDelta);
    final pOuterEndCtrl = pt(outerR, endAngle);

    final pEndOuter = pt(outerR - r, endAngle);
    final pEndInner = pt(innerR + r, endAngle);

    final pInnerEndCtrl = pt(innerR, endAngle);
    final pInnerEnd = pt(innerR, endAngle - innerDelta);
    final pInnerStartCtrl = pt(innerR, startAngle);

    final pStartInner = pt(innerR + r, startAngle);
    final pStartOuter = pt(outerR - r, startAngle);

    final outerArcRect = Rect.fromCircle(center: center, radius: outerR);
    final innerArcRect = Rect.fromCircle(center: center, radius: innerR);

    return Path()
      ..moveTo(pOuterStart.dx, pOuterStart.dy)
      ..arcTo(outerArcRect, startAngle + outerDelta, sweep - 2 * outerDelta, false)
      ..quadraticBezierTo(
        pOuterEndCtrl.dx,
        pOuterEndCtrl.dy,
        pEndOuter.dx,
        pEndOuter.dy,
      )
      ..lineTo(pEndInner.dx, pEndInner.dy)
      ..quadraticBezierTo(
        pInnerEndCtrl.dx,
        pInnerEndCtrl.dy,
        pInnerEnd.dx,
        pInnerEnd.dy,
      )
      ..arcTo(innerArcRect, endAngle - innerDelta, -(sweep - 2 * innerDelta), false)
      ..quadraticBezierTo(
        pInnerStartCtrl.dx,
        pInnerStartCtrl.dy,
        pStartInner.dx,
        pStartInner.dy,
      )
      ..lineTo(pStartOuter.dx, pStartOuter.dy)
      ..quadraticBezierTo(
        pOuterStartCtrl.dx,
        pOuterStartCtrl.dy,
        pOuterStart.dx,
        pOuterStart.dy,
      )
      ..close();
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.reveal != reveal ||
        oldDelegate.trackColor != trackColor;
  }
}
