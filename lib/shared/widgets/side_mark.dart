import 'package:flutter/material.dart';

enum SideMarkSide { home, away }

/// Heim = Kreis (O), Gast = Kreuz (X).
class SideMark extends StatelessWidget {
  const SideMark({required this.side, this.size = 20, super.key});

  const SideMark.home({this.size = 20, super.key}) : side = SideMarkSide.home;

  const SideMark.away({this.size = 20, super.key}) : side = SideMarkSide.away;

  final SideMarkSide side;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = side == SideMarkSide.home ? scheme.primary : scheme.secondary;
    return CustomPaint(
      size: Size.square(size),
      painter: _SideMarkPainter(side: side, color: color),
    );
  }
}

class _SideMarkPainter extends CustomPainter {
  const _SideMarkPainter({required this.side, required this.color});

  final SideMarkSide side;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.round;
    if (side == SideMarkSide.home) {
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width * 0.36,
        paint,
      );
      return;
    }
    final inset = size.width * 0.18;
    canvas.drawLine(
      Offset(inset, inset),
      Offset(size.width - inset, size.height - inset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SideMarkPainter oldDelegate) {
    return oldDelegate.side != side || oldDelegate.color != color;
  }
}
