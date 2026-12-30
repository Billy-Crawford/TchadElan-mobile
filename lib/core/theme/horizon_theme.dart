import 'package:flutter/material.dart';

import 'horizon_colors.dart';

/// Thème Direction C — Atelier (Clair : papier ivoire #FAF8F4, Sombre : ardoise nuit #11161C).
ThemeData buildHorizonTheme() => buildHorizonLightTheme();

ThemeData buildHorizonLightTheme() => _buildAtelierTheme(HorizonPalette.light);

ThemeData buildHorizonDarkTheme() => _buildAtelierTheme(HorizonPalette.dark);

ThemeData _buildAtelierTheme(HorizonPalette p) {
  final brightness = p.isDark ? Brightness.dark : Brightness.light;
  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: p.cobalt,
    onPrimary: p.isDark ? const Color(0xFF0A111A) : Colors.white,
    secondary: p.ochre,
    onSecondary: p.ink,
    error: p.errorFg,
    onError: Colors.white,
    surface: p.surface,
    onSurface: p.ink,
    surfaceContainerLowest: p.bg,
    outline: p.lineStrong,
  );

  final textTheme = TextTheme(
    headlineMedium: atelierSerif(
      color: p.ink,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.18,
      letterSpacing: -0.3,
    ),
    headlineSmall: atelierSerif(
      color: p.ink,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.22,
      letterSpacing: -0.25,
    ),
    titleMedium: TextStyle(
      color: p.ink,
      fontSize: 15.5,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.15,
      height: 1.3,
    ),
    bodyLarge: TextStyle(
      color: p.ink,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.48,
    ),
    bodyMedium: TextStyle(
      color: p.muted,
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
      height: 1.44,
    ),
    labelMedium: TextStyle(
      color: p.muted,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelSmall: TextStyle(
      color: p.muted,
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.9,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: p.bg,
    dividerColor: p.line,
    textTheme: textTheme,
    extensions: [p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: Border(
        bottom: BorderSide(color: p.line, width: 1),
      ),
      titleTextStyle: atelierSerif(
        color: p.ink,
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.line, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.ink,
        foregroundColor: p.bg,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        tapTargetSize: MaterialTapTargetSize.padded,
        elevation: 0,
        shadowColor: Colors.transparent,
        textStyle: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: p.surface,
        foregroundColor: p.ink,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        tapTargetSize: MaterialTapTargetSize.padded,
        side: BorderSide(color: p.lineStrong, width: 1),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.cobalt,
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return p.cobalt;
        return Colors.transparent;
      }),
      side: BorderSide(color: p.lineStrong, width: 1.5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      constraints: const BoxConstraints(minHeight: 46),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: TextStyle(color: p.subtle),
      labelStyle: TextStyle(
        color: p.muted,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.line, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.line, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.cobalt, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.errorFg, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.errorFg, width: 1.5),
      ),
    ),
  );
}
