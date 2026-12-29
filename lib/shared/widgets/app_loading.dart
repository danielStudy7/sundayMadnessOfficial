import 'package:flutter/material.dart';
import 'package:sunday_madness_official/shared/widgets/score_tiles.dart';

/// Einheitlicher Ladeindikator für Seiten und Buttons.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    this.size = 36,
    this.strokeWidth = 3,
    this.color,
    super.key,
  });

  /// Kompakter Indikator für Buttons / AppBar-Actions.
  const AppLoadingIndicator.small({this.color, super.key})
    : size = 20,
      strokeWidth = 2;

  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: strokeWidth, color: color),
    );
  }
}

/// Zentrierter Seiten-Ladezustand: leere Ziffernkacheln statt Spinner.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: ScoreTilesLoading());
  }
}
