import 'package:flutter/material.dart';

import 'horizon_colors.dart';

/// Thème Material 3 TchadÉlan v3.0 — Artisanat Apple HIG (zéro dépendance réseau).
ThemeData buildHorizonTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: HorizonColors.primary,
    onPrimary: Colors.white,
    secondary: HorizonColors.amber,
    onSecondary: HorizonColors.textPrimary,
    error: HorizonColors.errorFg,
    onError: Colors.white,
    surface: HorizonColors.surface,
    onSurface: HorizonColors.textPrimary,
    surfaceContainerLowest: HorizonColors.canvas,
    outline: HorizonColors.neutralBorder,
  );

  const textTheme = TextTheme(
    headlineSmall: TextStyle(
      color: HorizonColors.textPrimary,
      fontSize: 25,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.65,
      height: 1.18,
    ),
    titleMedium: TextStyle(
      color: HorizonColors.textPrimary,
      fontSize: 16.5,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.25,
      height: 1.3,
    ),
    bodyLarge: TextStyle(
      color: HorizonColors.textPrimary,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.48,
    ),
    bodyMedium: TextStyle(
      color: HorizonColors.textSecondary,
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
      height: 1.45,
    ),
    labelMedium: TextStyle(
      color: HorizonColors.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: HorizonColors.canvas,
    dividerColor: HorizonColors.cardBorder,
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: HorizonColors.canvas,
      foregroundColor: HorizonColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: HorizonColors.textPrimary,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
      ),
    ),
    cardTheme: CardThemeData(
      color: HorizonColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: HorizonColors.cardBorder, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: HorizonColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        elevation: 0,
        shadowColor: Colors.transparent,
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.15,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HorizonColors.primary,
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        side: const BorderSide(color: HorizonColors.neutralBorder, width: 1.2),
        textStyle: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HorizonColors.surfaceLow,
      constraints: const BoxConstraints(minHeight: 50),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: HorizonColors.textMuted),
      labelStyle: const TextStyle(
        color: HorizonColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HorizonColors.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HorizonColors.errorFg, width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HorizonColors.errorFg, width: 1.8),
      ),
    ),
  );
}
