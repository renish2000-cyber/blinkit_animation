import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconBuilder,
  });

  final String title;
  final String subtitle;
  final Widget Function(BuildContext context) iconBuilder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.cardIconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: iconBuilder(context),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiny "phone with hand tap" mark drawn with a CustomPainter so the cards
/// don't depend on raster assets.
class PhoneTapIcon extends StatelessWidget {
  const PhoneTapIcon({super.key, this.variant = PhoneIconVariant.tap});

  final PhoneIconVariant variant;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: CustomPaint(painter: _PhoneIconPainter(variant: variant)),
    );
  }
}

enum PhoneIconVariant { tap, signal, refund }

class _PhoneIconPainter extends CustomPainter {
  _PhoneIconPainter({required this.variant});

  final PhoneIconVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.18, size.height * 0.10,
          size.width * 0.50, size.height * 0.80),
      Radius.circular(size.width * 0.10),
    );

    final phoneFill = Paint()..color = const Color(0xFFE9D5A9);
    canvas.drawRRect(phoneRect, phoneFill);

    final phoneStroke = Paint()
      ..color = const Color(0xFF0C0C0C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawRRect(phoneRect, phoneStroke);

    // Screen inset.
    final screenRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.22, size.height * 0.18,
          size.width * 0.42, size.height * 0.55),
      Radius.circular(size.width * 0.04),
    );
    canvas.drawRRect(
      screenRect,
      Paint()..color = const Color(0xFFF6E9C5),
    );
    canvas.drawRRect(screenRect, phoneStroke);

    final accent = Paint()
      ..color = const Color(0xFF0C0C0C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    switch (variant) {
      case PhoneIconVariant.tap:
        // Hand/finger pointing — a circle (fingertip) overlapping the screen.
        canvas.drawCircle(
          Offset(size.width * 0.55, size.height * 0.50),
          size.width * 0.10,
          Paint()..color = const Color(0xFFF2D7A0),
        );
        canvas.drawCircle(
          Offset(size.width * 0.55, size.height * 0.50),
          size.width * 0.10,
          accent,
        );
        // Three little tap-radiation arcs.
        for (int i = 1; i <= 3; i++) {
          canvas.drawArc(
            Rect.fromCircle(
              center: Offset(size.width * 0.55, size.height * 0.50),
              radius: size.width * 0.10 + i * 2.0,
            ),
            -0.9,
            1.0,
            false,
            accent,
          );
        }
        break;
      case PhoneIconVariant.signal:
        // Signal waves coming from screen.
        final center = Offset(size.width * 0.43, size.height * 0.45);
        for (int i = 1; i <= 3; i++) {
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: i * 3.4),
            -2.4,
            1.3,
            false,
            accent,
          );
        }
        canvas.drawCircle(center, 1.4, Paint()..color = const Color(0xFF0C0C0C));
        break;
      case PhoneIconVariant.refund:
        // Curved arrow (refund/return).
        final arrowCenter = Offset(size.width * 0.43, size.height * 0.45);
        canvas.drawArc(
          Rect.fromCircle(center: arrowCenter, radius: size.width * 0.13),
          -3.0,
          4.4,
          false,
          accent,
        );
        // Arrowhead.
        final arrowPath = Path()
          ..moveTo(arrowCenter.dx + size.width * 0.13, arrowCenter.dy + 2)
          ..lineTo(arrowCenter.dx + size.width * 0.16, arrowCenter.dy - 3)
          ..lineTo(arrowCenter.dx + size.width * 0.10, arrowCenter.dy - 3)
          ..close();
        canvas.drawPath(arrowPath, Paint()..color = const Color(0xFF0C0C0C));
        break;
    }
  }

  @override
  bool shouldRepaint(_PhoneIconPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
