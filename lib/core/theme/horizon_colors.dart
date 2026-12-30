import 'package:flutter/material.dart';

/// Tokens statiques Atelier (valeurs mode clair par défaut pour compatibilité const).
/// Pour un rendu adaptatif clair / sombre, utiliser `context.palette` ([HorizonPalette]).
abstract final class HorizonColors {
  static const Color canvas = Color(0xFFFAF8F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF2EEE6);
  static const Color surfaceContainer = Color(0xFFEBE5DA);
  static const Color surfaceHigh = Color(0xFFE5DFD3);
  static const Color buttonTint = Color(0xFFFFFFFF);

  static const Color cardBorder = Color(0xFFE5DFD3);
  static const Color borderStrong = Color(0xFFD4CCB9);
  static const Color neutralBorder = Color(0xFFD4CCB9);

  static const Color ink = Color(0xFF14181F);
  static const Color primaryDeep = Color(0xFF163B9E);
  static const Color primary = Color(0xFF1D4ED8);
  static const Color primaryPressed = Color(0xFF1E40AF);
  static const Color primaryFixed = Color(0xFFEFF6FF);

  static const Color sage = Color(0xFF2F6F5E);
  static const Color amber = Color(0xFFB45309);
  static const Color amberGlow = Color(0xFFD97706);
  static const Color amberSoft = Color(0xFFFEF3C7);
  static const Color amberPressed = Color(0xFF92400E);

  static const Color crimson = Color(0xFFDC2626);
  static const Color crimsonSoft = Color(0xFFFEF2F2);

  static const Color focusBlue = Color(0xFF1D4ED8);

  static const Color textPrimary = Color(0xFF14181F);
  static const Color textSecondary = Color(0xFF5D6673);
  static const Color textMuted = Color(0xFF7A8390);

  static const Color emeraldDeep = Color(0xFF2F6F5E);
  static const Color emeraldBright = Color(0xFF2F6F5E);

  static const Color successFg = Color(0xFF2F6F5E);
  static const Color successBg = Color(0xFFF0FDF4);

  static const Color warningFg = Color(0xFF92400E);
  static const Color warningBg = Color(0xFFFEF7E6);

  static const Color infoFg = Color(0xFF1E40AF);
  static const Color infoBg = Color(0xFFEFF6FF);

  static const Color errorFg = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEF2F2);
}

/// Palette adaptative Direction C — Atelier (Papier ivoire / Ardoise nuit).
@immutable
class HorizonPalette extends ThemeExtension<HorizonPalette> {
  const HorizonPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surfaceSubtle,
    required this.ink,
    required this.muted,
    required this.subtle,
    required this.line,
    required this.lineStrong,
    required this.cobalt,
    required this.sage,
    required this.ochre,
    required this.warningBg,
    required this.warningFg,
    required this.errorBg,
    required this.errorFg,
    required this.errorBorder,
    required this.infoBg,
    required this.infoFg,
  });

  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surfaceSubtle;
  final Color ink;
  final Color muted;
  final Color subtle;
  final Color line;
  final Color lineStrong;
  final Color cobalt;
  final Color sage;
  final Color ochre;
  final Color warningBg;
  final Color warningFg;
  final Color errorBg;
  final Color errorFg;
  final Color errorBorder;
  final Color infoBg;
  final Color infoFg;

  static const HorizonPalette light = HorizonPalette(
    isDark: false,
    bg: Color(0xFFFAF8F4),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF2EEE6),
    ink: Color(0xFF14181F),
    muted: Color(0xFF5D6673),
    subtle: Color(0xFF7A8390),
    line: Color(0xFFE5DFD3),
    lineStrong: Color(0xFFD4CCB9),
    cobalt: Color(0xFF1D4ED8),
    sage: Color(0xFF2F6F5E),
    ochre: Color(0xFFB45309),
    warningBg: Color(0xFFFEF7E6),
    warningFg: Color(0xFF92400E),
    errorBg: Color(0xFFFEF2F2),
    errorFg: Color(0xFFDC2626),
    errorBorder: Color(0xFFFECACA),
    infoBg: Color(0xFFEFF6FF),
    infoFg: Color(0xFF1E40AF),
  );

  static const HorizonPalette dark = HorizonPalette(
    isDark: true,
    bg: Color(0xFF11161C),
    surface: Color(0xFF19212A),
    surfaceSubtle: Color(0xFF202A36),
    ink: Color(0xFFF3F4F6),
    muted: Color(0xFF93A1B2),
    subtle: Color(0xFF7E8E9F),
    line: Color(0xFF283340),
    lineStrong: Color(0xFF384657),
    cobalt: Color(0xFF60A5FA),
    sage: Color(0xFF4ADE80),
    ochre: Color(0xFFFBBF24),
    warningBg: Color(0xFF2A2213),
    warningFg: Color(0xFFFCD34D),
    errorBg: Color(0xFF2C1618),
    errorFg: Color(0xFFF87171),
    errorBorder: Color(0xFF5C2629),
    infoBg: Color(0xFF162235),
    infoFg: Color(0xFF93C5FD),
  );

  @override
  HorizonPalette copyWith({
    bool? isDark,
    Color? bg,
    Color? surface,
    Color? surfaceSubtle,
    Color? ink,
    Color? muted,
    Color? subtle,
    Color? line,
    Color? lineStrong,
    Color? cobalt,
    Color? sage,
    Color? ochre,
    Color? warningBg,
    Color? warningFg,
    Color? errorBg,
    Color? errorFg,
    Color? errorBorder,
    Color? infoBg,
    Color? infoFg,
  }) {
    return HorizonPalette(
      isDark: isDark ?? this.isDark,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      subtle: subtle ?? this.subtle,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      cobalt: cobalt ?? this.cobalt,
      sage: sage ?? this.sage,
      ochre: ochre ?? this.ochre,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      errorBg: errorBg ?? this.errorBg,
      errorFg: errorFg ?? this.errorFg,
      errorBorder: errorBorder ?? this.errorBorder,
      infoBg: infoBg ?? this.infoBg,
      infoFg: infoFg ?? this.infoFg,
    );
  }

  @override
  HorizonPalette lerp(ThemeExtension<HorizonPalette>? other, double t) {
    if (other is! HorizonPalette) return this;
    return HorizonPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      cobalt: Color.lerp(cobalt, other.cobalt, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      ochre: Color.lerp(ochre, other.ochre, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
      errorFg: Color.lerp(errorFg, other.errorFg, t)!,
      errorBorder: Color.lerp(errorBorder, other.errorBorder, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
    );
  }
}

extension HorizonThemeX on BuildContext {
  HorizonPalette get palette =>
      Theme.of(this).extension<HorizonPalette>() ?? HorizonPalette.light;
}

/// Style typographique éditorial Serif (Georgia sur Apple, Noto Serif natif sur Android).
TextStyle atelierSerif({
  required Color color,
  double fontSize = 22,
  FontWeight fontWeight = FontWeight.w700,
  double? height,
  double? letterSpacing,
  List<FontFeature>? fontFeatures,
}) {
  return TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: const ['serif'],
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height,
    letterSpacing: letterSpacing,
    fontFeatures: fontFeatures,
  );
}
