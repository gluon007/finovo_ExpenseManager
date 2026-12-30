import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../models/finovo_models.dart';

/// Smooth dual-line chart (`Spending` vs `Budget`) matching the Statistics screen.
class FinovoTrendLineChart extends StatelessWidget {
  const FinovoTrendLineChart({
    super.key,
    required this.points,
    required this.currencySymbol,
  });

  final List<TrendPoint> points;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final maxRaw = points.fold<double>(
      1,
      (m, p) => math.max(m, math.max(p.spending, p.budget)),
    );
    final maxY = ((maxRaw / 1500).ceil() * 1500).clamp(1500, 999999).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 196,
          width: double.infinity,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: FinovoDurations.slow,
            curve: FinovoDurations.emphasized,
            builder: (context, progress, _) {
              return RepaintBoundary(
                child: CustomPaint(
                  painter: _TrendLinePainter(
                    points: points,
                    maxY: maxY,
                    progress: progress,
                    spendingColor: colors.red,
                    budgetColor: colors.primaryGreen,
                    gridColor: colors.border.withValues(alpha: 0.6),
                    labelColor: colors.textSecondary,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: FinovoSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(color: colors.red, label: 'Spending'),
            const SizedBox(width: FinovoSpacing.lg),
            _LegendDot(color: colors.primaryGreen, label: 'Budget'),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: FinovoTypography.labelS.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  const _TrendLinePainter({
    required this.points,
    required this.maxY,
    required this.progress,
    required this.spendingColor,
    required this.budgetColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<TrendPoint> points;
  final double maxY;
  final double progress;
  final Color spendingColor;
  final Color budgetColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const leftPad = 42.0;
    const rightPad = 12.0;
    const topPad = 10.0;
    const bottomPad = 24.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    // 5 horizontal grid ticks matching Figma (0, 1500, 3000, 4500, 6000)
    const ticks = 4;
    for (var i = 0; i <= ticks; i++) {
      final frac = i / ticks;
      final y = topPad + chartH * (1 - frac);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );

      final value = (maxY * frac).round();
      final tp = TextPainter(
        text: TextSpan(
          text: '$value',
          style: TextStyle(
            color: labelColor,
            fontSize: 11,
            fontFamily: FinovoTypography.fontFamily,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }

    final stepX = points.length > 1 ? chartW / (points.length - 1) : 0.0;

    final budgetOffsets = <Offset>[];
    final spendOffsets = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final x = leftPad + stepX * i;
      final by = topPad + chartH * (1 - (points[i].budget / maxY).clamp(0, 1));
      final sy = topPad + chartH * (1 - (points[i].spending / maxY).clamp(0, 1));
      budgetOffsets.add(Offset(x, by));
      spendOffsets.add(Offset(x, sy));

      final xLabel = TextPainter(
        text: TextSpan(
          text: points[i].label,
          style: TextStyle(
            color: labelColor,
            fontSize: 11,
            fontFamily: FinovoTypography.fontFamily,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      xLabel.paint(canvas, Offset(x - xLabel.width / 2, size.height - 16));
    }

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(0, 0, leftPad + chartW * progress + 6, size.height),
    );

    _drawSmoothLine(canvas, budgetOffsets, budgetColor, fillOpacity: 0.08);
    _drawSmoothLine(canvas, spendOffsets, spendingColor, fillOpacity: 0.14);

    for (final p in budgetOffsets) {
      canvas.drawCircle(p, 3.5, Paint()..color = budgetColor);
    }
    for (final p in spendOffsets) {
      canvas.drawCircle(p, 3.5, Paint()..color = spendingColor);
    }

    canvas.restore();
  }

  void _drawSmoothLine(
    Canvas canvas,
    List<Offset> pts,
    Color color, {
    required double fillOpacity,
  }) {
    if (pts.isEmpty) return;
    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final prev = pts[i - 1];
      final curr = pts[i];
      final cx = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(cx, prev.dy, cx, curr.dy, curr.dx, curr.dy);
    }

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    final bottomY = pts.fold<double>(pts.first.dy, (m, p) => math.max(m, p.dy)) + 12;
    final fillPath = Path.from(linePath)
      ..lineTo(pts.last.dx, bottomY)
      ..lineTo(pts.first.dx, bottomY)
      ..close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: fillOpacity),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, pts.last.dx, bottomY));
    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.maxY != maxY ||
        oldDelegate.progress != progress ||
        oldDelegate.spendingColor != spendingColor ||
        oldDelegate.budgetColor != budgetColor;
  }
}

/// Vertical rounded bar chart matching `Category Comparison` in Statistics.
class FinovoComparisonBarChart extends StatelessWidget {
  const FinovoComparisonBarChart({
    super.key,
    required this.items,
  });

  final List<(String label, double value, Color color)> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final maxRaw = items.fold<double>(1, (m, e) => math.max(m, e.$2));
    final maxY = ((maxRaw / 450).ceil() * 450).clamp(450, 999999).toDouble();

    return SizedBox(
      height: 204,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: FinovoDurations.slow,
        curve: FinovoDurations.emphasized,
        builder: (context, progress, _) {
          return RepaintBoundary(
            child: CustomPaint(
              painter: _BarChartPainter(
                items: items,
                maxY: maxY,
                progress: progress,
                gridColor: colors.border.withValues(alpha: 0.6),
                labelColor: colors.textSecondary,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.items,
    required this.maxY,
    required this.progress,
    required this.gridColor,
    required this.labelColor,
  });

  final List<(String label, double value, Color color)> items;
  final double maxY;
  final double progress;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty) return;

    const leftPad = 40.0;
    const rightPad = 8.0;
    const topPad = 10.0;
    const bottomPad = 28.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    const ticks = 4;
    for (var i = 0; i <= ticks; i++) {
      final frac = i / ticks;
      final y = topPad + chartH * (1 - frac);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );

      final value = (maxY * frac).round();
      final tp = TextPainter(
        text: TextSpan(
          text: '$value',
          style: TextStyle(
            color: labelColor,
            fontSize: 11,
            fontFamily: FinovoTypography.fontFamily,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }

    final slotW = chartW / items.length;
    final barW = math.min(28.0, slotW * 0.56);

    for (var i = 0; i < items.length; i++) {
      final (label, value, color) = items[i];
      final barH = (value / maxY).clamp(0.0, 1.0) * chartH * progress;
      final cx = leftPad + slotW * i + slotW / 2;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW / 2, topPad + chartH - barH, barW, barH),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(rect, Paint()..color = color);

      final shortLabel = label.length > 7 ? '${label.substring(0, 6)}.' : label;
      final lp = TextPainter(
        text: TextSpan(
          text: shortLabel,
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontFamily: FinovoTypography.fontFamily,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      lp.paint(canvas, Offset(cx - lp.width / 2, size.height - 18));
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.items != items ||
        oldDelegate.maxY != maxY ||
        oldDelegate.progress != progress;
  }
}
