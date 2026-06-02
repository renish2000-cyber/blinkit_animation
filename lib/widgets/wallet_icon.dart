import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// Custom-painted "blinkit MONEY" wallet icon: a rounded golden body with a
/// green wedge-shaped flap rising off the top-left and a white rupee glyph.
class WalletIcon extends StatelessWidget {
  const WalletIcon({super.key, this.size = 130});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _WalletPainter()),
    );
  }
}

class _WalletPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft drop shadow under the wallet body.
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.10, h * 0.78, w * 0.80, h * 0.12),
      const Radius.circular(40),
    );
    canvas.drawRRect(
      shadowRect,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    // Wallet body: rounded square with a gold gradient.
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.10, h * 0.24, w * 0.80, h * 0.66),
      Radius.circular(w * 0.13),
    );
    final bodyGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.walletGoldLight,
        AppColors.walletGold,
        AppColors.walletGoldDark,
      ],
      stops: [0.0, 0.50, 1.0],
    );
    canvas.drawRRect(
      bodyRect,
      Paint()..shader = bodyGradient.createShader(bodyRect.outerRect),
    );

    // A subtle top-edge highlight on the body.
    final highlightPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [
          Colors.white.withValues(alpha: 0.28),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(bodyRect.outerRect);
    canvas.drawRRect(bodyRect, highlightPaint);

    // Wallet flap: a wedge / pentagon-ish shape that rises off the top-left
    // edge of the body and slants down to the body's top-right.
    final flapPath = Path();
    final flapLeftX = w * 0.20;
    final flapLeftTopY = h * 0.30;
    final flapLeftBottomY = h * 0.40;
    final flapTopY = h * 0.06;
    final flapPeakX = w * 0.36;
    final flapRightX = w * 0.66;
    final flapRightTopY = h * 0.16;
    final flapRightBottomY = h * 0.30;

    flapPath.moveTo(flapLeftX, flapLeftBottomY);
    flapPath.lineTo(flapLeftX + 4, flapLeftTopY);
    flapPath.quadraticBezierTo(
      flapLeftX + 8, flapTopY,
      flapPeakX, flapTopY,
    );
    flapPath.lineTo(flapRightX - 6, flapRightTopY - 4);
    flapPath.quadraticBezierTo(
      flapRightX + 2, flapRightTopY,
      flapRightX, flapRightBottomY,
    );
    flapPath.close();

    final flapBounds = flapPath.getBounds();
    canvas.drawPath(
      flapPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.walletFlapLight,
            AppColors.walletFlap,
            AppColors.walletFlapDark,
          ],
        ).createShader(flapBounds),
    );

    // Small dark crease where the flap meets the body.
    canvas.drawLine(
      Offset(flapLeftX + 2, flapLeftBottomY - 1),
      Offset(flapRightX, flapRightBottomY - 1),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke,
    );

    // Rupee glyph (white, drawn vectorially).
    _drawRupee(canvas, Offset(w * 0.50, h * 0.62), w * 0.30);
  }

  /// Draws an Indian Rupee glyph (₹) as a vector so we don't depend on a font.
  /// Two horizontal bars at the top, a left-side stem, a rounded bowl, and a
  /// diagonal leg dropping to the bottom-right.
  void _drawRupee(Canvas canvas, Offset center, double symbolSize) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = symbolSize * 0.12;

    final left = center.dx - symbolSize * 0.36;
    final right = center.dx + symbolSize * 0.36;
    final top = center.dy - symbolSize * 0.46;
    final bottom = center.dy + symbolSize * 0.46;
    final w = right - left;
    final h = bottom - top;

    // Two horizontal bars at the top.
    canvas.drawLine(Offset(left, top), Offset(right, top), paint);
    canvas.drawLine(
      Offset(left, top + h * 0.24),
      Offset(right, top + h * 0.24),
      paint,
    );

    // Vertical stem.
    canvas.drawLine(
      Offset(left + w * 0.22, top + h * 0.04),
      Offset(left + w * 0.22, bottom),
      paint,
    );

    // Bowl on the right of the stem, between the second bar and mid-height.
    final bowlRect = Rect.fromLTRB(
      left + w * 0.22,
      top + h * 0.24,
      right - w * 0.06,
      top + h * 0.62,
    );
    canvas.drawArc(bowlRect, -1.55, 3.15, false, paint);

    // Diagonal leg from the bowl down to the bottom-right.
    canvas.drawLine(
      Offset(left + w * 0.34, top + h * 0.56),
      Offset(right - w * 0.02, bottom),
      paint,
    );
  }

  @override
  bool shouldRepaint(_WalletPainter oldDelegate) => false;
}
