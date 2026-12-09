import 'package:flutter/material.dart';

import 'horizon_colors.dart';

/// Thème Material 3 N'Djamena Horizon 2.0 (typographie éditoriale + zéro dépendance réseau).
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
      fontSize: 23,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      height: 1.22,
    ),
    titleMedium: TextStyle(
      color: HorizonColors.textPrimary,
      fontSize: 16.5,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      height: 1.32,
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
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: HorizonColors.canvas,
    dividerColor: HorizonColors.neutralBorder,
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
        letterSpacing: -0.3,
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
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        elevation: 0,
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HorizonColors.primary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        side: const BorderSide(color: HorizonColors.neutralBorder, width: 1.3),
        textStyle: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HorizonColors.canvas,
      constraints: const BoxConstraints(minHeight: 48),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: HorizonColors.textMuted),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HorizonColors.neutralBorder, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HorizonColors.focusBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HorizonColors.errorFg, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: HorizonColors.errorFg, width: 2),
      ),
    ),
  );
}
