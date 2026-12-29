import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../themes/atlantic_colors.dart';
import '../themes/atlantic_motion.dart';

/// Anel circular de progresso animado (60 FPS, respeitando movimento reduzido).
class AtlanticProgressRing extends StatelessWidget {
  const AtlanticProgressRing({
    super.key,
    required this.progress,
    this.size = 64,
    this.reducedMotion = false,
  });

  final double progress;
  final double size;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    final clamped = progress.clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: clamped),
      duration: AtlanticMotion.duration(
        context,
        normalMs: 420,
        userPrefersReduced: reducedMotion,
      ),
      curve: AtlanticMotion.easeOut,
      builder: (context, value, _) {
        final pct = (value * 100).round();
        return Semantics(
          label: 'Progresso da compra: $pct por cento',
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(size),
                  painter: _RingPainter(
                    progress: value,
                    trackColor: p.canvas,
                    startColor: p.primary,
                    endColor: p.progress,
                  ),
                ),
                Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: size * 0.22,
                    fontWeight: FontWeight.w800,
                    color: p.progress,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 7) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweep = math.pi * 2 * progress;
    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [startColor, endColor],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweep, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      trackColor != oldDelegate.trackColor ||
      endColor != oldDelegate.endColor;
}
