// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Design tokens and theme configuration for Frsync across dark and light modes.
@immutable
class FrsyncColors extends ThemeExtension<FrsyncColors> {
  const FrsyncColors({
    required this.canvasTop,
    required this.canvasMid,
    required this.canvasBottom,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceInset,
    required this.terminalBg,
    required this.terminalText,
    required this.border,
    required this.borderSubtle,
    required this.borderHighlight,
    required this.accent,
    required this.accentForeground,
    required this.sky,
    required this.amber,
    required this.coral,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.cardShadow,
    required this.controlShadow,
    required this.runGradientStart,
    required this.runGradientEnd,
    required this.dryRunGradientStart,
    required this.dryRunGradientEnd,
  });

  final Color canvasTop;
  final Color canvasMid;
  final Color canvasBottom;

  final Color surface;
  final Color surfaceElevated;
  final Color surfaceInset;
  final Color terminalBg;
  final Color terminalText;

  final Color border;
  final Color borderSubtle;
  final Color borderHighlight;

  final Color accent;
  final Color accentForeground;
  final Color sky;
  final Color amber;
  final Color coral;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color cardShadow;
  final Color controlShadow;

  final Color runGradientStart;
  final Color runGradientEnd;
  final Color dryRunGradientStart;
  final Color dryRunGradientEnd;

  static const dark = FrsyncColors(
    canvasTop: Color(0xFF090E14),
    canvasMid: Color(0xFF0D141C),
    canvasBottom: Color(0xFF070B10),
    surface: Color(0xFF111A23),
    surfaceElevated: Color(0xFF16212C),
    surfaceInset: Color(0xFF0A1017),
    terminalBg: Color(0xFF060A0F),
    terminalText: Color(0xFFCBD5E1),
    border: Color(0xFF22303E),
    borderSubtle: Color(0xFF1A2530),
    borderHighlight: Color(0xFF33475B),
    accent: Color(0xFF3EE0B8),
    accentForeground: Color(0xFF07221C),
    sky: Color(0xFF60A5FA),
    amber: Color(0xFFF59E0B),
    coral: Color(0xFFF87171),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
    cardShadow: Color(0x28000000),
    controlShadow: Color(0x33000000),
    runGradientStart: Color(0xFF4CE8C0),
    runGradientEnd: Color(0xFF28C6A0),
    dryRunGradientStart: Color(0xFF60A5FA),
    dryRunGradientEnd: Color(0xFF38BDF8),
  );

  static const light = FrsyncColors(
    canvasTop: Color(0xFFF4F7FA),
    canvasMid: Color(0xFFEEF3F8),
    canvasBottom: Color(0xFFE7EEF5),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFF8FAFC),
    surfaceInset: Color(0xFFF1F5F9),
    terminalBg: Color(0xFFF1F5F9),
    terminalText: Color(0xFF1E293B),
    border: Color(0xFFD8E1EB),
    borderSubtle: Color(0xFFE5ECF3),
    borderHighlight: Color(0xFFB8C7D9),
    accent: Color(0xFF0A7E72),
    accentForeground: Color(0xFFFFFFFF),
    sky: Color(0xFF2563EB),
    amber: Color(0xFFB45309),
    coral: Color(0xFFDC2626),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    cardShadow: Color(0x120F172A),
    controlShadow: Color(0x1A0F172A),
    runGradientStart: Color(0xFF0D9488),
    runGradientEnd: Color(0xFF0F766E),
    dryRunGradientStart: Color(0xFF3B82F6),
    dryRunGradientEnd: Color(0xFF2563EB),
  );

  static FrsyncColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<FrsyncColors>() ??
        (theme.brightness == Brightness.light ? light : dark);
  }

  @override
  FrsyncColors copyWith({
    Color? canvasTop,
    Color? canvasMid,
    Color? canvasBottom,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceInset,
    Color? terminalBg,
    Color? terminalText,
    Color? border,
    Color? borderSubtle,
    Color? borderHighlight,
    Color? accent,
    Color? accentForeground,
    Color? sky,
    Color? amber,
    Color? coral,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? cardShadow,
    Color? controlShadow,
    Color? runGradientStart,
    Color? runGradientEnd,
    Color? dryRunGradientStart,
    Color? dryRunGradientEnd,
  }) {
    return FrsyncColors(
      canvasTop: canvasTop ?? this.canvasTop,
      canvasMid: canvasMid ?? this.canvasMid,
      canvasBottom: canvasBottom ?? this.canvasBottom,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceInset: surfaceInset ?? this.surfaceInset,
      terminalBg: terminalBg ?? this.terminalBg,
      terminalText: terminalText ?? this.terminalText,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderHighlight: borderHighlight ?? this.borderHighlight,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      sky: sky ?? this.sky,
      amber: amber ?? this.amber,
      coral: coral ?? this.coral,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      cardShadow: cardShadow ?? this.cardShadow,
      controlShadow: controlShadow ?? this.controlShadow,
      runGradientStart: runGradientStart ?? this.runGradientStart,
      runGradientEnd: runGradientEnd ?? this.runGradientEnd,
      dryRunGradientStart: dryRunGradientStart ?? this.dryRunGradientStart,
      dryRunGradientEnd: dryRunGradientEnd ?? this.dryRunGradientEnd,
    );
  }

  @override
  FrsyncColors lerp(covariant ThemeExtension<FrsyncColors>? other, double t) {
    if (other is! FrsyncColors) return this;
    return FrsyncColors(
      canvasTop: Color.lerp(canvasTop, other.canvasTop, t)!,
      canvasMid: Color.lerp(canvasMid, other.canvasMid, t)!,
      canvasBottom: Color.lerp(canvasBottom, other.canvasBottom, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceInset: Color.lerp(surfaceInset, other.surfaceInset, t)!,
      terminalBg: Color.lerp(terminalBg, other.terminalBg, t)!,
      terminalText: Color.lerp(terminalText, other.terminalText, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderHighlight: Color.lerp(borderHighlight, other.borderHighlight, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentForeground: Color.lerp(
        accentForeground,
        other.accentForeground,
        t,
      )!,
      sky: Color.lerp(sky, other.sky, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      controlShadow: Color.lerp(controlShadow, other.controlShadow, t)!,
      runGradientStart: Color.lerp(
        runGradientStart,
        other.runGradientStart,
        t,
      )!,
      runGradientEnd: Color.lerp(runGradientEnd, other.runGradientEnd, t)!,
      dryRunGradientStart: Color.lerp(
        dryRunGradientStart,
        other.dryRunGradientStart,
        t,
      )!,
      dryRunGradientEnd: Color.lerp(
        dryRunGradientEnd,
        other.dryRunGradientEnd,
        t,
      )!,
    );
  }
}

ThemeData buildFrsyncTheme([Brightness brightness = Brightness.dark]) {
  final palette = brightness == Brightness.dark
      ? FrsyncColors.dark
      : FrsyncColors.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    extensions: [palette],
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      surface: palette.surface,
      primary: palette.accent,
      secondary: palette.sky,
      error: palette.coral,
    ),
    scaffoldBackgroundColor: palette.canvasTop,
    dividerColor: palette.border,
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.borderHighlight),
      ),
      textStyle: TextStyle(
        color: palette.textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.surfaceElevated,
      contentTextStyle: TextStyle(
        color: palette.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.borderHighlight),
      ),
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        color: palette.textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleMedium: TextStyle(
        color: palette.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      bodyMedium: TextStyle(color: palette.textSecondary, fontSize: 13),
      labelLarge: const TextStyle(fontWeight: FontWeight.w600),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.textPrimary,
        backgroundColor: palette.surfaceInset,
        side: BorderSide(color: palette.border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surfaceInset,
      isDense: true,
      labelStyle: TextStyle(color: palette.textSecondary, fontSize: 13),
      hintStyle: TextStyle(color: palette.textMuted, fontSize: 13),
      prefixIconColor: palette.textMuted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: palette.border),
        borderRadius: const BorderRadius.all(Radius.circular(11)),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: palette.border),
        borderRadius: const BorderRadius.all(Radius.circular(11)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: palette.accent, width: 1.5),
        borderRadius: const BorderRadius.all(Radius.circular(11)),
      ),
      disabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: palette.borderSubtle),
        borderRadius: const BorderRadius.all(Radius.circular(11)),
      ),
    ),
  );
}
