import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/design/app_spacing.dart';
import 'package:sunday_madness_official/core/theme.dart';

enum ScoreTileSize { small, medium, large, hero }

enum ScoreTileTone { neutral, home, away, muted, gold }

/// Anzeigetafel aus einzelnen Ziffernkacheln mit Mittelnaht.
class ScoreTiles extends StatelessWidget {
  const ScoreTiles({
    required this.value,
    this.size = ScoreTileSize.large,
    this.tone = ScoreTileTone.neutral,
    super.key,
  });

  final String value;
  final ScoreTileSize size;
  final ScoreTileTone tone;

  @override
  Widget build(BuildContext context) {
    final metrics = _metrics(size);
    final color = _color(context, tone);
    final chars = value.split('');

    return Semantics(
      label: value,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final char in chars)
            if (_isTile(char))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: _DigitTile(
                  char: char,
                  width: metrics.width,
                  height: metrics.height,
                  fontSize: metrics.fontSize,
                  color: color,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Text(
                  char,
                  style: TextStyle(
                    fontFamily: AppTheme.displayFont,
                    fontWeight: FontWeight.w700,
                    fontSize: metrics.fontSize,
                    height: 1,
                    color: color,
                  ),
                ),
              ),
        ],
      ),
    );
  }

  static bool _isTile(String char) =>
      char != ',' && char != '.' && char != ':' && char != '–' && char != '-';

  static Color _color(BuildContext context, ScoreTileTone tone) {
    final scheme = Theme.of(context).colorScheme;
    return switch (tone) {
      ScoreTileTone.neutral => scheme.onSurface,
      ScoreTileTone.home => scheme.primary,
      ScoreTileTone.away => scheme.secondary,
      ScoreTileTone.muted => scheme.onSurfaceVariant,
      ScoreTileTone.gold => scheme.tertiary,
    };
  }

  static ({double width, double height, double fontSize}) _metrics(
    ScoreTileSize size,
  ) {
    return switch (size) {
      ScoreTileSize.small => (width: 20, height: 36, fontSize: 28),
      ScoreTileSize.medium => (width: 22, height: 39, fontSize: 30),
      ScoreTileSize.large => (width: 32, height: 57, fontSize: 44),
      ScoreTileSize.hero => (width: 40, height: 73, fontSize: 56),
    };
  }
}

class _DigitTile extends StatelessWidget {
  const _DigitTile({
    required this.char,
    required this.width,
    required this.height,
    required this.fontSize,
    required this.color,
  });

  final String char;
  final double width;
  final double height;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.tile),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            scheme.surfaceContainerLowest,
            scheme.surfaceContainerLowest,
            scheme.surfaceContainer,
            scheme.surfaceContainer,
            scheme.surfaceContainerLowest,
            scheme.surfaceContainerLowest,
          ],
          stops: const [0, 0.49, 0.49, 0.51, 0.51, 1],
        ),
      ),
      child: Text(
        char,
        style: TextStyle(
          fontFamily: AppTheme.displayFont,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
          height: 1,
          color: color,
        ),
      ),
    );
  }
}

/// Leere Kacheln als Ladezustand, nacheinander aufleuchtend.
class ScoreTilesLoading extends StatefulWidget {
  const ScoreTilesLoading({this.count = 2, super.key});

  final int count;

  @override
  State<ScoreTilesLoading> createState() => _ScoreTilesLoadingState();
}

class _ScoreTilesLoadingState extends State<ScoreTilesLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.count; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Opacity(
                opacity: _opacityFor(i),
                child: const ScoreTiles(value: ' ', size: ScoreTileSize.small),
              ),
            ],
          ],
        );
      },
    );
  }

  double _opacityFor(int index) {
    final phase = (_controller.value + index / widget.count) % 1;
    return 0.35 + (0.65 * (1 - (phase - 0.5).abs() * 2).clamp(0, 1));
  }
}
