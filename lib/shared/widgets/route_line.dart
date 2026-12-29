import 'package:flutter/material.dart';

/// Gestrichelte Play-Route mit Pfeil, für Leerzustände und Rivalitäten.
class RouteLine extends StatelessWidget {
  const RouteLine({this.width = 110, this.height = 40, this.color, super.key});

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _RouteLinePainter(
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _RouteLinePainter extends CustomPainter {
  const _RouteLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.03, size.height * 0.8)
      ..lineTo(size.width * 0.38, size.height * 0.8)
      ..lineTo(size.width * 0.55, size.height * 0.22)
      ..lineTo(size.width * 0.86, size.height * 0.22);

    _drawDashed(canvas, path, paint);

    final arrow = Path()
      ..moveTo(size.width * 0.85, size.height * 0.08)
      ..lineTo(size.width * 0.98, size.height * 0.22)
      ..lineTo(size.width * 0.85, size.height * 0.38)
      ..close();
    canvas.drawPath(arrow, Paint()..color = color);
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0;
      const gap = 5.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RouteLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
