import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

  static TextStyle _amiri(TextStyle style) => GoogleFonts.amiri(textStyle: style);

  static TextTheme _textTheme(Color primary, Color secondary) {
    return GoogleFonts.amiriTextTheme(
      TextTheme(
        headlineLarge: _amiri(TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primary)),
        headlineMedium: _amiri(TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: primary)),
        titleLarge: _amiri(TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primary)),
        titleMedium: _amiri(TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: primary)),
        titleSmall: _amiri(TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primary)),
        bodyLarge: _amiri(TextStyle(fontSize: 16, color: primary, height: 1.5)),
        bodyMedium: _amiri(TextStyle(fontSize: 14, color: secondary, height: 1.5)),
        bodySmall: _amiri(TextStyle(fontSize: 12, color: secondary, height: 1.4)),
        labelLarge: _amiri(TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primary)),
      ),
    );
  }

  static InputDecorationTheme _inputTheme({
    required Color fill,
    required Color border,
    required Color focused,
    required Color label,
  }) {
    OutlineInputBorder borderWith(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      labelStyle: _amiri(TextStyle(fontSize: 14, color: label)),
      hintStyle: _amiri(TextStyle(fontSize: 14, color: label.withValues(alpha: 0.7))),
      prefixIconColor: gold,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: borderWith(border),
      enabledBorder: borderWith(border),
      focusedBorder: borderWith(focused, 1.5),
      errorBorder: borderWith(const Color(0xFFD32F2F)),
      focusedErrorBorder: borderWith(const Color(0xFFD32F2F), 1.5),
    );
  }

  static ButtonStyle _filledStyle(Color bg, Color fg) {
    return ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: bg.withValues(alpha: 0.55),
      disabledForegroundColor: Colors.white70,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: _amiri(const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }

  static ButtonStyle _outlinedStyle(Color color) {
    return OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color.withValues(alpha: 0.6)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: _amiri(const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)),
    );
  }

  static ButtonStyle _textStyle(Color color) {
    return TextButton.styleFrom(
      foregroundColor: color,
      textStyle: _amiri(const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
    );
  }

  static const PageTransitionsTheme _transitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
    },
  );

  static ThemeData _buildLight() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        onPrimary: Colors.white,
        secondary: gold,
        onSecondary: Colors.white,
        tertiary: primaryBlueLight,
        surface: lightCard,
        onSurface: lightText,
        error: Color(0xFFC62828),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _amiri(
          const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
      ),
      textTheme: _textTheme(lightText, lightTextSecondary),
      inputDecorationTheme: _inputTheme(
        fill: const Color(0xFFF3F5F9),
        border: const Color(0xFFDDE2EA),
        focused: primaryBlue,
        label: lightTextSecondary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: _filledStyle(primaryBlue, Colors.white)),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _outlinedStyle(primaryBlue)),
      textButtonTheme: TextButtonThemeData(style: _textStyle(primaryBlue)),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF14324D),
        contentTextStyle: _amiri(const TextStyle(fontSize: 14.5, color: Colors.white)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: lightCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFFE6E9EF), thickness: 1, space: 1),
      iconTheme: const IconThemeData(color: primaryBlue),
      pageTransitionsTheme: _transitions,
      splashFactory: InkRipple.splashFactory,
    );
  }

  static ThemeData _buildDark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF4AA3E0),
        onPrimary: Colors.white,
        secondary: goldLight,
        onSecondary: Color(0xFF0B1623),
        tertiary: primaryBlueLight,
        surface: darkCard,
        onSurface: darkText,
        error: Color(0xFFEF5350),
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _amiri(
          const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
      ),
      textTheme: _textTheme(darkText, darkTextSecondary),
      inputDecorationTheme: _inputTheme(
        fill: const Color(0xFF0F1D2E),
        border: Colors.white.withValues(alpha: 0.12),
        focused: const Color(0xFF4AA3E0),
        label: darkTextSecondary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _filledStyle(primaryBlue, Colors.white),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _outlinedStyle(goldLight),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _textStyle(const Color(0xFF7DC0F2)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1E3A5F),
        contentTextStyle: _amiri(const TextStyle(fontSize: 14.5, color: Colors.white)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: Colors.white.withValues(alpha: 0.10),
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: Color(0xFFD4AC4E)),
      pageTransitionsTheme: _transitions,
      splashFactory: InkRipple.splashFactory,
    );
  }

  static ThemeData lightTheme = _buildLight();
  static ThemeData darkTheme = _buildDark();
}
