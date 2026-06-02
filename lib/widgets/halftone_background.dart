import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class HalftoneBackground extends StatelessWidget {
  const HalftoneBackground({super.key, this.intensity = 0.5});

  final double intensity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.background,
                  AppColors.backgroundDeep,
                ],
                stops: [0.0, 1.0],
              ),
            ),
          ),
          CustomPaint(
            painter: _HalftonePainter(intensity: intensity),
          ),
        ],
      ),
    );
  }
}

class _HalftonePainter extends CustomPainter {
  _HalftonePainter({required this.intensity});

  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (intensity <= 0) return;

    final paint = Paint()..style = PaintingStyle.fill;
    const double spacing = 10.0;
    final double patternHeight = size.height * 0.20;

    for (double y = 0; y < patternHeight; y += spacing) {
      final rowIndex = (y / spacing).floor();
      final double xOffset = rowIndex.isEven ? 0 : spacing / 2;

      // Top is densest; fades as we move down.
      final double t = (y / patternHeight).clamp(0.0, 1.0);
      final double fade = (1.0 - t) * intensity;
      final double radius = 2.6 * fade + 0.4;
      final double opacity = (0.55 * fade).clamp(0.0, 1.0);

      paint.color = AppColors.halftoneYellow.withValues(alpha: opacity);

      for (double x = -spacing + xOffset; x < size.width + spacing; x += spacing) {
        canvas.drawCircle(Offset(x, y + 6), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_HalftonePainter oldDelegate) => oldDelegate.intensity != intensity;
}
