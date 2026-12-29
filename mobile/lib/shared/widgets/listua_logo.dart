import 'package:flutter/material.dart';
import '../../core/theme/atlantic_colors.dart';

/// Logotipo oficial do Listua (cesta estilizada + linhas de lista + ponto vivo verde-água).
class ListuaLogo extends StatelessWidget {
  const ListuaLogo({
    super.key,
    this.size = 32,
    this.showWordmark = true,
  });

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final p = context.atlantic;
    return Semantics(
      label: 'Listua',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _ListuaMarkPainter(
              handleColor: p.primary,
              bodyColor: p.textPrimary,
              lineColor: p.primarySoft,
              dotColor: p.progress,
            ),
          ),
          if (showWordmark) ...[
            SizedBox(width: size * 0.28),
            Text(
              'Listua',
              style: TextStyle(
                fontSize: size * 0.72,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: p.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ListuaMarkPainter extends CustomPainter {
  const _ListuaMarkPainter({
    required this.handleColor,
    required this.bodyColor,
    required this.lineColor,
    required this.dotColor,
  });

  final Color handleColor;
  final Color bodyColor;
  final Color lineColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    final strokeWidth = 4.4 * s;

    final handlePaint = Paint()
      ..color = handleColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final handlePath = Path()
      ..moveTo(19 * s, 25 * s)
      ..lineTo(25.5 * s, 14.5 * s)
      ..quadraticBezierTo(32 * s, 9.5 * s, 38.5 * s, 14.5 * s)
      ..lineTo(45 * s, 25 * s);
    canvas.drawPath(handlePath, handlePaint);

    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;

    final bodyPath = Path()
      ..moveTo(11 * s, 26.5 * s)
      ..lineTo(53 * s, 26.5 * s)
      ..lineTo(48.2 * s, 48 * s)
      ..quadraticBezierTo(47 * s, 53 * s, 41.5 * s, 53 * s)
      ..lineTo(22.5 * s, 53 * s)
      ..quadraticBezierTo(17 * s, 53 * s, 15.8 * s, 48 * s)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.8 * s
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(21.5 * s, 36.5 * s), Offset(34 * s, 36.5 * s), linePaint);
    canvas.drawLine(Offset(21.5 * s, 44 * s), Offset(30 * s, 44 * s), linePaint);

    final dotPaint = Paint()..color = dotColor;
    canvas.drawCircle(Offset(41.5 * s, 40.2 * s), 4.5 * s, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _ListuaMarkPainter oldDelegate) =>
      handleColor != oldDelegate.handleColor ||
      bodyColor != oldDelegate.bodyColor ||
      lineColor != oldDelegate.lineColor ||
      dotColor != oldDelegate.dotColor;
}
