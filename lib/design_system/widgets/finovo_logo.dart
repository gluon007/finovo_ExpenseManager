import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';

/// Custom-painted Finovo "F + upward arrow" brand mark derived from the
/// Brand Visual Identity Board in Figma.
class FinovoLogo extends StatelessWidget {
  const FinovoLogo({
    super.key,
    this.size = 36,
    this.monochromeColor,
  });

  final double size;
  final Color? monochromeColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _FinovoLogoPainter(monochromeColor: monochromeColor),
    );
  }
}

class _FinovoLogoPainter extends CustomPainter {
  const _FinovoLogoPainter({this.monochromeColor});

  final Color? monochromeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shaderRect = Rect.fromLTWH(0, 0, w, h);
    final stemPaint = Paint()..style = PaintingStyle.fill;
    final midPaint = Paint()..style = PaintingStyle.fill;
    final topPaint = Paint()..style = PaintingStyle.fill;

    if (monochromeColor != null) {
      stemPaint.color = monochromeColor!;
      midPaint.color = monochromeColor!;
      topPaint.color = monochromeColor!;
    } else {
      stemPaint.shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [FinovoColors.brandNavy, FinovoColors.brandBlue],
      ).createShader(shaderRect);

      midPaint.shader = const LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [FinovoColors.brandBlue, FinovoColors.brandEmerald],
      ).createShader(shaderRect);

      topPaint.shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.topRight,
        colors: [FinovoColors.brandForestGreen, FinovoColors.brandEmerald],
      ).createShader(shaderRect);
    }

    // Left vertical angled stem of the F.
    final stem = Path()
      ..moveTo(w * 0.16, h * 0.88)
      ..lineTo(w * 0.28, h * 0.24)
      ..quadraticBezierTo(w * 0.30, h * 0.16, w * 0.38, h * 0.16)
      ..lineTo(w * 0.48, h * 0.16)
      ..lineTo(w * 0.33, h * 0.90)
      ..close();
    canvas.drawPath(stem, stemPaint);

    // Lower diagonal bar sweeping right like a growth bar.
    final midBar = Path()
      ..moveTo(w * 0.32, h * 0.56)
      ..lineTo(w * 0.72, h * 0.38)
      ..lineTo(w * 0.68, h * 0.52)
      ..lineTo(w * 0.29, h * 0.70)
      ..close();
    canvas.drawPath(midBar, midPaint);

    // Upper arrow crossbar with sharp arrowhead pointing up-right.
    final arrow = Path()
      ..moveTo(w * 0.34, h * 0.30)
      ..lineTo(w * 0.70, h * 0.14)
      ..lineTo(w * 0.65, h * 0.08)
      ..lineTo(w * 0.90, h * 0.12)
      ..lineTo(w * 0.78, h * 0.34)
      ..lineTo(w * 0.74, h * 0.26)
      ..lineTo(w * 0.30, h * 0.46)
      ..close();
    canvas.drawPath(arrow, topPaint);
  }

  @override
  bool shouldRepaint(covariant _FinovoLogoPainter oldDelegate) {
    return oldDelegate.monochromeColor != monochromeColor;
  }
}
