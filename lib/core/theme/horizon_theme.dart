import 'package:flutter/material.dart';

import 'horizon_colors.dart';

/// Thème Apple Cupertino sobre : surfaces blanches plates sur fond #F2F2F7, zéro ombre portée.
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
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.7,
      height: 1.18,
    ),
    titleMedium: TextStyle(
      color: HorizonColors.textPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.25,
      height: 1.3,
    ),
    bodyLarge: TextStyle(
      color: HorizonColors.textPrimary,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      color: HorizonColors.textSecondary,
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
      height: 1.4,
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
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
      ),
    ),
    cardTheme: CardThemeData(
      color: HorizonColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: HorizonColors.cardBorder, width: 0.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: HorizonColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        elevation: 0,
        shadowColor: Colors.transparent,
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HorizonColors.primary,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        side: const BorderSide(color: HorizonColors.neutralBorder, width: 1),
        textStyle: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HorizonColors.surfaceLow,
      constraints: const BoxConstraints(minHeight: 48),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: const TextStyle(color: HorizonColors.textMuted),
      labelStyle: const TextStyle(
        color: HorizonColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: HorizonColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: HorizonColors.errorFg, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: HorizonColors.errorFg, width: 1.6),
      ),
    ),
  );
}
