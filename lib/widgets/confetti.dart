import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.animation,
    this.particleCount = 70,
    this.seed = 7,
  });

  /// An animation whose value goes 0 → 1 over the lifetime of the confetti
  /// burst. Pass the confetti sub-Animation (not the master controller) so
  /// particles fade out cleanly when the burst is meant to be over.
  final Animation<double> animation;
  final int particleCount;
  final int seed;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final random = Random(widget.seed);
    _particles = List.generate(
      widget.particleCount,
      (_) => _Particle.random(random),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: widget.animation,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: widget.animation.value,
              particles: _particles,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  _Particle({
    required this.startXFraction,
    required this.endXFraction,
    required this.startYFraction,
    required this.endYFraction,
    required this.delay,
    required this.duration,
    required this.color,
    required this.width,
    required this.height,
    required this.rotationStart,
    required this.rotationSpeed,
    required this.swayAmplitude,
    required this.swayFrequency,
  });

  final double startXFraction;
  final double endXFraction;
  final double startYFraction;
  final double endYFraction;
  final double delay;
  final double duration;
  final Color color;
  final double width;
  final double height;
  final double rotationStart;
  final double rotationSpeed;
  final double swayAmplitude;
  final double swayFrequency;

  factory _Particle.random(Random r) {
    final colorList = AppColors.confettiColors;
    final delay = r.nextDouble() * 0.18;
    // Constrain duration so every particle finishes (and fades out) by the
    // time the parent animation reaches 1.0. Otherwise some particles freeze
    // mid-fade at progress=1.0 with residual alpha.
    final maxDuration = (1.0 - delay).clamp(0.3, 0.8);
    final duration = 0.45 + r.nextDouble() * (maxDuration - 0.45);
    return _Particle(
      startXFraction: r.nextDouble(),
      endXFraction: r.nextDouble() * 0.8 + 0.1,
      startYFraction: -0.05 - r.nextDouble() * 0.15,
      endYFraction: 0.55 + r.nextDouble() * 0.35,
      delay: delay,
      duration: duration,
      color: colorList[r.nextInt(colorList.length)],
      width: 5 + r.nextDouble() * 5,
      height: 9 + r.nextDouble() * 8,
      rotationStart: r.nextDouble() * 2 * pi,
      rotationSpeed: (r.nextDouble() - 0.5) * 8,
      swayAmplitude: 8 + r.nextDouble() * 22,
      swayFrequency: 1.0 + r.nextDouble() * 2.0,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress, required this.particles});

  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final localProgress =
          ((progress - p.delay) / p.duration).clamp(0.0, 1.0);
      if (localProgress <= 0) continue;

      // Ease-out for vertical motion (looks like gravity slowing).
      final easedY = 1 - pow(1 - localProgress, 2).toDouble();
      final dy = (p.startYFraction +
              (p.endYFraction - p.startYFraction) * easedY) *
          size.height;

      // Linear interpolation for horizontal drift, with sway sin overlay.
      final baseX =
          (p.startXFraction + (p.endXFraction - p.startXFraction) * localProgress) *
              size.width;
      final sway =
          sin(localProgress * p.swayFrequency * 2 * pi) * p.swayAmplitude;
      final dx = baseX + sway;

      // Fade in fast, then fade out near the end of the particle's life.
      double alpha;
      if (localProgress < 0.1) {
        alpha = localProgress / 0.1;
      } else if (localProgress > 0.75) {
        alpha = ((1 - localProgress) / 0.25).clamp(0.0, 1.0);
      } else {
        alpha = 1.0;
      }

      final rotation = p.rotationStart + p.rotationSpeed * localProgress;

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(rotation);
      paint.color = p.color.withValues(alpha: alpha * 0.95);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: p.width,
        height: p.height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.4)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
