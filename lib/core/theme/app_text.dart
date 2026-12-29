import 'package:flutter/material.dart';

/// Runtime-controlled text styles. All bundled fonts (Amiri, Noto Naskh,
/// Noto Sans Arabic, Droid Kufi) work completely offline.
class AppText {
  static String fontFamily = 'Amiri';

  static TextStyle amiri({
    TextStyle? textStyle,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? height,
    double? letterSpacing,
    double? wordSpacing,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
    List<Shadow>? shadows,
    Paint? foreground,
    Paint? background,
    String? debugLabel,
    TextLeadingDistribution? leadingDistribution,
    TextBaseline? textBaseline,
    Locale? locale,
    String? package,
    List<String>? fontFamilyFallback,
    bool? inherit,
    TextOverflow? overflow,
  }) {
    final base = TextStyle(
      fontFamily: fontFamily,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      height: height,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
      shadows: shadows,
      foreground: foreground,
      background: background,
      debugLabel: debugLabel,
      leadingDistribution: leadingDistribution,
      textBaseline: textBaseline,
      locale: locale,
      inherit: inherit ?? true,
    );
    if (textStyle != null) return textStyle.copyWith(
      fontFamily: fontFamily,
      color: color ?? textStyle.color,
      fontSize: fontSize ?? textStyle.fontSize,
      fontWeight: fontWeight ?? textStyle.fontWeight,
      fontStyle: fontStyle ?? textStyle.fontStyle,
      height: height ?? textStyle.height,
      letterSpacing: letterSpacing ?? textStyle.letterSpacing,
      wordSpacing: wordSpacing ?? textStyle.wordSpacing,
      decoration: decoration ?? textStyle.decoration,
      shadows: shadows ?? textStyle.shadows,
      foreground: foreground ?? textStyle.foreground,
      background: background ?? textStyle.background,
    );
    return base;
  }

  static TextTheme theme(TextTheme base) {
    TextStyle? f(TextStyle? style) => style == null || style.fontFamily != null
        ? style
        : style.copyWith(fontFamily: fontFamily);
    return base.copyWith(
      displayLarge: f(base.displayLarge),
      displayMedium: f(base.displayMedium),
      displaySmall: f(base.displaySmall),
      headlineLarge: f(base.headlineLarge),
      headlineMedium: f(base.headlineMedium),
      headlineSmall: f(base.headlineSmall),
      titleLarge: f(base.titleLarge),
      titleMedium: f(base.titleMedium),
      titleSmall: f(base.titleSmall),
      bodyLarge: f(base.bodyLarge),
      bodyMedium: f(base.bodyMedium),
      bodySmall: f(base.bodySmall),
      labelLarge: f(base.labelLarge),
      labelMedium: f(base.labelMedium),
      labelSmall: f(base.labelSmall),
    );
  }
}
