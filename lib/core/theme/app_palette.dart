import 'package:flutter/material.dart';

/// Available full color palettes. Every palette derives the app bars,
/// backgrounds, cards, borders and surfaces so a single choice re-themes the
/// entire app (not just the buttons).
class ColorPaletteOption {
  final String label;
  final Color primary;

  const ColorPaletteOption(this.label, this.primary);
}

const List<ColorPaletteOption> kColorPaletteOptions = [
  ColorPaletteOption('أزرق ملكي', Color(0xFF1565A8)),
  ColorPaletteOption('زمردي', Color(0xFF1B7F5C)),
  ColorPaletteOption('أزرق ليلي', Color(0xFF283593)),
  ColorPaletteOption('بنفسجي', Color(0xFF5B3E96)),
  ColorPaletteOption('عنابي', Color(0xFF8E244D)),
  ColorPaletteOption('تركوازي', Color(0xFF00796B)),
  ColorPaletteOption('رمادي فاخر', Color(0xFF455A64)),
  ColorPaletteOption('برتقالي دافئ', Color(0xFFB85C00)),
  ColorPaletteOption('زيتوني', Color(0xFF4E7A27)),
  ColorPaletteOption('نيلي', Color(0xFF3949AB)),
];

/// Shape/corner style presets.
class CornerStyleOption {
  final String id;
  final String label;
  final double radius;

  const CornerStyleOption(this.id, this.label, this.radius);
}

const List<CornerStyleOption> kCornerStyleOptions = [
  CornerStyleOption('rounded', 'حواف دائرية', 18),
  CornerStyleOption('soft', 'حواف ناعمة', 12),
  CornerStyleOption('sharp', 'حواف حادة', 4),
  CornerStyleOption('pill', 'حواف كبسولية', 28),
];

/// Bundled Arabic font families. All fonts are shipped inside the app so they
/// work fully offline.
class FontFamilyOption {
  final String id;
  final String label;

  const FontFamilyOption(this.id, this.label);
}

const List<FontFamilyOption> kFontFamilyOptions = [
  FontFamilyOption('Amiri', 'أميري (كلاسيكي)'),
  FontFamilyOption('NotoNaskhArabic', 'نسخ (واضح)'),
  FontFamilyOption('NotoSansArabic', 'نسخ عصري'),
  FontFamilyOption('DroidKufi', 'كوفي'),
];

class SiraajPalette extends ThemeExtension<SiraajPalette> {
  final bool isDark;
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color accent;
  final Color accentLight;
  final Color accentSoft;
  final Color accentDark;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color appBar;
  final Color text;
  final Color muted;
  final Color border;
  final Color success;
  final Color danger;
  final Color warning;
  final Color onPrimary;

  const SiraajPalette({
    required this.isDark,
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.accent,
    required this.accentLight,
    required this.accentSoft,
    required this.accentDark,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.appBar,
    required this.text,
    required this.muted,
    required this.border,
    required this.success,
    required this.danger,
    required this.warning,
    required this.onPrimary,
  });

  factory SiraajPalette.resolve({
    required bool isDark,
    required Color primarySeed,
    required Color accentSeed,
    Color? primaryOverride,
    Color? accentOverride,
    Color? backgroundOverride,
    Color? surfaceOverride,
    Color? fieldOverride,
    Color? textOverride,
  }) {
    final resolvedDark = backgroundOverride != null
        ? backgroundOverride.computeLuminance() < 0.45
        : isDark;
    final primaryBase = primaryOverride ?? primarySeed;
    final accentBase = accentOverride ?? accentSeed;
    final pHsl = HSLColor.fromColor(primaryBase);
    final aHsl = HSLColor.fromColor(accentBase);

    HSLColor tune(HSLColor hsl, {double? hue, double? sat, double? light}) =>
        HSLColor.fromAHSL(
          hsl.alpha,
          (hue ?? hsl.hue) % 360,
          (sat ?? hsl.saturation).clamp(0.0, 1.0),
          (light ?? hsl.lightness).clamp(0.0, 1.0),
        );

    final primary = primaryOverride != null
        ? primaryOverride
        : (resolvedDark
            ? tune(pHsl, light: pHsl.lightness < 0.42 ? 0.58 : pHsl.lightness)
                .toColor()
            : primaryBase);
    final primaryDark = tune(pHsl, sat: pHsl.saturation * 0.78, light: 0.17)
        .toColor();
    final primaryLight = tune(
      pHsl,
      light: (pHsl.lightness + 0.12).clamp(0.35, 0.72),
    ).toColor();

    final accent = accentBase;
    final accentLight = tune(
      aHsl,
      light: (aHsl.lightness + 0.13).clamp(0.45, 0.78),
    ).toColor();
    final accentSoft = tune(
      aHsl,
      sat: aHsl.saturation * 0.65,
      light: (aHsl.lightness + 0.34).clamp(0.68, 0.88),
    ).toColor();
    final accentDark = tune(
      aHsl,
      sat: aHsl.saturation * 0.9,
      light: (aHsl.lightness - 0.12).clamp(0.16, 0.45),
    ).toColor();

    final background = backgroundOverride ??
        (resolvedDark
            ? tune(pHsl, sat: pHsl.saturation * 0.55, light: 0.065).toColor()
            : Color.lerp(const Color(0xFFF5F6F8), primaryBase, 0.035)!);
    final surface = surfaceOverride ??
        (resolvedDark
            ? tune(pHsl, sat: pHsl.saturation * 0.50, light: 0.115).toColor()
            : Colors.white);
    final surfaceAlt = fieldOverride ??
        (resolvedDark
            ? tune(pHsl, sat: pHsl.saturation * 0.48, light: 0.16).toColor()
            : Color.lerp(surface, primaryBase, 0.055)!);
    final appBar = resolvedDark
        ? tune(pHsl, sat: pHsl.saturation * 0.80, light: 0.24).toColor()
        : primary;
    final text = textOverride ??
        (resolvedDark ? const Color(0xFFF0E8D8) : const Color(0xFF1A1A1A));
    final muted = textOverride != null
        ? Color.lerp(textOverride, background, 0.38)!
        : (resolvedDark ? const Color(0xFF9FB0CA) : const Color(0xFF5F6B7A));
    final border = resolvedDark
        ? Colors.white.withValues(alpha: 0.11)
        : Color.lerp(const Color(0xFFE1E6EE), primaryBase, 0.06)!;

    return SiraajPalette(
      isDark: resolvedDark,
      primary: primary,
      primaryDark: primaryDark,
      primaryLight: primaryLight,
      accent: accent,
      accentLight: accentLight,
      accentSoft: accentSoft,
      accentDark: accentDark,
      background: background,
      surface: surface,
      surfaceAlt: surfaceAlt,
      appBar: appBar,
      text: text,
      muted: muted,
      border: border,
      success: resolvedDark ? const Color(0xFF66BB6A) : const Color(0xFF2E7D32),
      danger: resolvedDark ? const Color(0xFFEF5350) : const Color(0xFFC62828),
      warning: resolvedDark ? const Color(0xFFFFB74D) : const Color(0xFFE38B00),
      onPrimary: primaryOverride != null && primaryOverride.computeLuminance() > 0.55
          ? const Color(0xFF1A1A1A)
          : Colors.white,
    );
  }

  @override
  SiraajPalette copyWith({
    bool? isDark,
    Color? primary,
    Color? primaryDark,
    Color? primaryLight,
    Color? accent,
    Color? accentLight,
    Color? accentSoft,
    Color? accentDark,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? appBar,
    Color? text,
    Color? muted,
    Color? border,
    Color? success,
    Color? danger,
    Color? warning,
    Color? onPrimary,
  }) {
    return SiraajPalette(
      isDark: isDark ?? this.isDark,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primaryLight: primaryLight ?? this.primaryLight,
      accent: accent ?? this.accent,
      accentLight: accentLight ?? this.accentLight,
      accentSoft: accentSoft ?? this.accentSoft,
      accentDark: accentDark ?? this.accentDark,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      appBar: appBar ?? this.appBar,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
      onPrimary: onPrimary ?? this.onPrimary,
    );
  }

  @override
  SiraajPalette lerp(ThemeExtension<SiraajPalette>? other, double t) {
    if (other is! SiraajPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return SiraajPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      primary: mix(primary, other.primary),
      primaryDark: mix(primaryDark, other.primaryDark),
      primaryLight: mix(primaryLight, other.primaryLight),
      accent: mix(accent, other.accent),
      accentLight: mix(accentLight, other.accentLight),
      accentSoft: mix(accentSoft, other.accentSoft),
      accentDark: mix(accentDark, other.accentDark),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      appBar: mix(appBar, other.appBar),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      border: mix(border, other.border),
      success: mix(success, other.success),
      danger: mix(danger, other.danger),
      warning: mix(warning, other.warning),
      onPrimary: mix(onPrimary, other.onPrimary),
    );
  }
}

/// Global runtime palette used by every screen. [apply] is called from the
/// root widget whenever the effective (user + admin) appearance changes, and
/// the whole widget tree rebuilds through the updated [ThemeData].
class AppColors {
  static SiraajPalette _current = SiraajPalette.resolve(
    isDark: true,
    primarySeed: kColorPaletteOptions.first.primary,
    accentSeed: const Color(0xFFB8922A),
  );
  static bool _gradient = false;

  static SiraajPalette get palette => _current;
  static bool get isDark => _current.isDark;
  static bool get backgroundGradientEnabled => _gradient;

  static void apply(SiraajPalette palette) {
    _current = palette;
  }

  static void setBackgroundGradient(bool enabled) {
    _gradient = enabled;
  }

  /// Transparent when the user/admin enabled the gradient background so the
  /// root gradient decoration shows through; otherwise the solid background.
  static Color get scaffoldColor => _gradient ? Colors.transparent : background;

  static LinearGradient get backgroundGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          background,
          Color.lerp(background, primary, isDark ? 20 : 11)!
              .withValues(alpha: 1),
        ],
      );

  static Color get primary => _current.primary;
  static Color get primaryDark => _current.primaryDark;
  static Color get primaryLight => _current.primaryLight;
  static Color get appBar => _current.appBar;
  static Color get accent => _current.accent;
  static Color get accentLight => _current.accentLight;
  static Color get accentSoft => _current.accentSoft;
  static Color get accentDark => _current.accentDark;
  static Color get background => _current.background;
  static Color get surface => _current.surface;
  static Color get surfaceAlt => _current.surfaceAlt;
  static Color get field => _current.surfaceAlt;
  static Color get text => _current.text;
  static Color get muted => _current.muted;
  static Color get border => _current.border;
  static Color get success => _current.success;
  static Color get danger => _current.danger;
  static Color get warning => _current.warning;
  static Color get onPrimary => _current.onPrimary;
}
