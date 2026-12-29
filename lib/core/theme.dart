import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/design/app_spacing.dart';

/// Dunkles Playbook-Theme: Nachtfläche, Signal-Koralle, Eis und Titelgold.
abstract final class AppTheme {
  static const Color nacht = Color(0xFF08161B);
  static const Color tafel = Color(0xFF0F242B);
  static const Color tafelHoch = Color(0xFF183640);
  static const Color ziffernkachel = Color(0xFF040D10);
  static const Color signal = Color(0xFFFF7F50);
  static const Color eis = Color(0xFF86CDF5);
  static const Color titelgold = Color(0xFFF4D06F);
  static const Color fehler = Color(0xFFFF9C9C);
  static const Color kreide = Color(0xFFEDF4F1);
  static const Color kreideMatt = Color(0xFF9DB7BB);
  static const Color kante = Color(0xFF5B828E);
  static const Color linie = Color(0xFF2A4C57);

  /// Aliase für bestehende Highlight-Stellen.
  static const Color turfGreen = signal;
  static const Color trophyAmber = titelgold;
  static const Color midnightField = nacht;
  static const Color penaltyRed = fehler;

  static const String bodyFont = 'Barlow';
  static const String displayFont = 'Saira Extra Condensed';

  static ColorScheme get _darkScheme => const ColorScheme(
    brightness: Brightness.dark,
    primary: signal,
    onPrimary: nacht,
    primaryContainer: tafelHoch,
    onPrimaryContainer: kreide,
    secondary: eis,
    onSecondary: nacht,
    secondaryContainer: tafelHoch,
    onSecondaryContainer: kreide,
    tertiary: titelgold,
    onTertiary: nacht,
    tertiaryContainer: tafelHoch,
    onTertiaryContainer: titelgold,
    error: fehler,
    onError: nacht,
    errorContainer: Color(0xFF3A2224),
    onErrorContainer: fehler,
    surface: nacht,
    onSurface: kreide,
    onSurfaceVariant: kreideMatt,
    outline: kante,
    outlineVariant: linie,
    shadow: Colors.transparent,
    scrim: Color(0xCC040D10),
    inverseSurface: kreide,
    onInverseSurface: nacht,
    inversePrimary: signal,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: ziffernkachel,
    surfaceContainerLow: tafel,
    surfaceContainer: tafel,
    surfaceContainerHigh: tafelHoch,
    surfaceContainerHighest: tafelHoch,
  );

  static ThemeData get dark => _build(_darkScheme);

  /// Die App läuft grundsätzlich im dunklen Theme.
  static ThemeData get light => dark;

  static TextTheme _textTheme(ColorScheme scheme) {
    const display = displayFont;
    const body = bodyFont;
    TextStyle displayStyle(double size, {FontWeight weight = FontWeight.w700}) {
      return TextStyle(
        fontFamily: display,
        fontWeight: weight,
        fontSize: size,
        height: 1,
        color: scheme.onSurface,
      );
    }

    TextStyle bodyStyle(
      double size, {
      FontWeight weight = FontWeight.w400,
      Color? color,
      double height = 1.4,
    }) {
      return TextStyle(
        fontFamily: body,
        fontWeight: weight,
        fontSize: size,
        height: height,
        color: color ?? scheme.onSurface,
      );
    }

    return TextTheme(
      displayLarge: displayStyle(62),
      displayMedium: displayStyle(46),
      displaySmall: displayStyle(34),
      headlineLarge: displayStyle(46),
      headlineMedium: displayStyle(34),
      headlineSmall: displayStyle(28),
      titleLarge: displayStyle(26),
      titleMedium: bodyStyle(16, weight: FontWeight.w600),
      titleSmall: bodyStyle(14, weight: FontWeight.w600),
      bodyLarge: bodyStyle(16),
      bodyMedium: bodyStyle(15),
      bodySmall: bodyStyle(14, color: scheme.onSurfaceVariant),
      labelLarge: bodyStyle(16, weight: FontWeight.w600),
      labelMedium: bodyStyle(14, weight: FontWeight.w600),
      labelSmall: bodyStyle(13, weight: FontWeight.w600),
    );
  }

  static ThemeData _build(ColorScheme colorScheme) {
    final textTheme = _textTheme(colorScheme);
    final radius = BorderRadius.circular(AppRadii.surface);
    final shape = RoundedRectangleBorder(borderRadius: radius);

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.headlineMedium,
        toolbarHeight: 64,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        labelStyle: textTheme.bodySmall,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: textTheme.labelLarge,
          shape: shape,
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: colorScheme.outline),
          textStyle: textTheme.labelLarge,
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          textStyle: textTheme.labelLarge,
          shape: shape,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          foregroundColor: colorScheme.onSurface,
          shape: shape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: shape,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        color: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        elevation: 0,
        shape: shape,
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        elevation: 0,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.surface),
          ),
        ),
        dragHandleColor: colorScheme.outline,
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.onSurface,
        contentTextStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.surface,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: shape,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: colorScheme.surfaceContainerHigh,
        side: BorderSide(color: colorScheme.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        labelStyle: textTheme.labelSmall,
        padding: const EdgeInsets.symmetric(horizontal: 9),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: colorScheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: colorScheme.onSurface,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
        dividerColor: colorScheme.outlineVariant,
        overlayColor: WidgetStatePropertyAll(
          colorScheme.primary.withValues(alpha: 0.08),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      listTileTheme: ListTileThemeData(
        shape: shape,
        iconColor: colorScheme.onSurface,
        textColor: colorScheme.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.primary,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimary),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelSmall?.copyWith(
          color: colorScheme.primary,
        ),
        unselectedLabelTextStyle: textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surfaceContainerHigh,
        elevation: 0,
        shape: shape,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.surfaceContainerLowest,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: radius,
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: colorScheme.onSurface),
      ),
    );
  }
}

/// Überschriften skalieren ab 600 px Breite.
abstract final class AppTypography {
  static TextStyle pageTitle(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Theme.of(
      context,
    ).textTheme.headlineMedium!.copyWith(fontSize: wide ? 46 : 34);
  }
}
