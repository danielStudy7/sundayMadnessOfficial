import 'package:flutter/material.dart';

/// Spielfeld-Linien hinter Hero-Flächen.
class YardField extends StatelessWidget {
  const YardField({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 6,
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: ColoredBox(
        color: scheme.surfaceContainer,
        child: CustomPaint(
          painter: _YardFieldPainter(
            line: const Color(0xFF17333D),
            hash: const Color(0xFF3A6370),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _YardFieldPainter extends CustomPainter {
  const _YardFieldPainter({required this.line, required this.hash});

  final Color line;
  final Color hash;

  @override
  void paint(Canvas canvas, Size size) {
    final yard = Paint()
      ..color = line
      ..strokeWidth = 1.5;
    for (var x = 70.0; x < size.width; x += 70) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), yard);
    }

    final hashPaint = Paint()
      ..color = hash
      ..strokeWidth = 1.5;
    for (var x = 14.0; x < size.width; x += 14) {
      canvas.drawLine(Offset(x, 0), Offset(x, 8), hashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _YardFieldPainter oldDelegate) {
    return oldDelegate.line != line || oldDelegate.hash != hash;
  }
}
