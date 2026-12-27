import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_text.dart';

class AppTheme {
  static const Color primaryBlue = Color(0xFF1565A8);
  static const Color primaryBlueLight = Color(0xFF2180CC);
  static const Color gold = Color(0xFFB8922A);
  static const Color goldLight = Color(0xFFD4AC4E);

  static const Color lightBackground = Color(0xFFF5F6F8);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF5F6B7A);

  static const Color darkBackground = Color(0xFF0B1623);
  static const Color darkCard = Color(0xFF132033);
  static const Color darkText = Color(0xFFF0E8D8);
  static const Color darkTextSecondary = Color(0xFF9FB0CA);

  static TextStyle _font(TextStyle style) => AppText.amiri(textStyle: style);

  static TextTheme _textTheme(Color primary, Color secondary) {
    return AppText.theme(
      TextTheme(
        headlineLarge: _font(TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primary)),
        headlineMedium: _font(TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: primary)),
        titleLarge: _font(TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primary)),
        titleMedium: _font(TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: primary)),
        titleSmall: _font(TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primary)),
        bodyLarge: _font(TextStyle(fontSize: 16, color: primary, height: 1.5)),
        bodyMedium: _font(TextStyle(fontSize: 14, color: secondary, height: 1.5)),
        bodySmall: _font(TextStyle(fontSize: 12, color: secondary, height: 1.4)),
        labelLarge: _font(TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primary)),
      ),
    );
  }

  static InputDecorationTheme _inputTheme({
    required Color fill,
    required Color border,
    required Color focused,
    required Color label,
    required Color accent,
    required Color danger,
    required double radius,
  }) {
    OutlineInputBorder borderWith(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      labelStyle: _font(TextStyle(fontSize: 14, color: label)),
      hintStyle: _font(TextStyle(fontSize: 14, color: label.withValues(alpha: 0.7))),
      prefixIconColor: accent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: borderWith(border),
      enabledBorder: borderWith(border),
      focusedBorder: borderWith(focused, 1.5),
      errorBorder: borderWith(danger),
      focusedErrorBorder: borderWith(danger, 1.5),
    );
  }

  static ButtonStyle _filledStyle(Color bg, Color fg, double radius) {
    return ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: bg.withValues(alpha: 0.55),
      disabledForegroundColor: Colors.white70,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      textStyle: _font(const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }

  static ButtonStyle _outlinedStyle(Color color, double radius) {
    return OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color.withValues(alpha: 0.6)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      textStyle: _font(const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)),
    );
  }

  static ButtonStyle _textStyle(Color color) {
    return TextButton.styleFrom(
      foregroundColor: color,
      textStyle: _font(const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
    );
  }

  static PageTransitionsTheme _transitions(bool reducedMotion) {
    if (reducedMotion) {
      return const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      );
    }
    return const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      },
    );
  }

  /// Builds a complete ThemeData from the active palette, corner style and
  /// bundled font family.
  static ThemeData build({
    required SiraajPalette palette,
    double radius = 18,
    bool reducedMotion = false,
  }) {
    final isDark = palette.isDark;
    final primary = palette.primary;
    final accent = palette.accent;
    final schema = isDark
        ? ColorScheme.dark(
            primary: primary,
            onPrimary: palette.onPrimary,
            secondary: accent,
            onSecondary: isDark ? palette.background : Colors.white,
            tertiary: palette.primaryLight,
            surface: palette.surface,
            onSurface: palette.text,
            error: palette.danger,
            onError: Colors.white,
          )
        : ColorScheme.light(
            primary: primary,
            onPrimary: palette.onPrimary,
            secondary: accent,
            onSecondary: Colors.white,
            tertiary: palette.primaryLight,
            surface: palette.surface,
            onSurface: palette.text,
            error: palette.danger,
            onError: Colors.white,
          );

    final buttonRadius = radius.clamp(4.0, 30.0);
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      fontFamily: AppText.fontFamily,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      colorScheme: schema,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.appBar,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _font(
          TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: AppText.fontFamily,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        clipBehavior: Clip.antiAlias,
      ),
      textTheme: _textTheme(palette.text, palette.muted),
      inputDecorationTheme: _inputTheme(
        fill: palette.surfaceAlt,
        border: palette.border,
        focused: primary,
        label: palette.muted,
        accent: accent,
        danger: palette.danger,
        radius: buttonRadius.clamp(4.0, 26.0),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _filledStyle(primary, palette.onPrimary, buttonRadius),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _outlinedStyle(isDark ? accent : primary, buttonRadius),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _textStyle(isDark ? palette.primaryLight : primary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.appBar,
        contentTextStyle: _font(const TextStyle(fontSize: 14.5, color: Colors.white)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(buttonRadius)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius + 6)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        titleTextStyle: _font(
          TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: palette.text),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      dividerTheme: DividerThemeData(color: palette.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: primary),
      pageTransitionsTheme: _transitions(reducedMotion),
      splashFactory: InkRipple.splashFactory,
      extensions: [palette],
    );
  }

  static ThemeData lightTheme = build(
    palette: SiraajPalette.resolve(
      isDark: false,
      primarySeed: primaryBlue,
      accentSeed: gold,
    ),
  );
  static ThemeData darkTheme = build(
    palette: SiraajPalette.resolve(
      isDark: true,
      primarySeed: primaryBlue,
      accentSeed: gold,
    ),
  );
}
