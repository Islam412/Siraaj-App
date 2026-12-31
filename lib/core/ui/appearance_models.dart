import 'dart:convert';

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// A section entry shown on the home screen. The catalog is centralized so the
/// home screen, per-user personalization and the admin UI config all agree on
/// routes, titles and default icons.
class AppFeature {
  final String route;
  final String title;
  final String titleEn;
  final String subtitle;
  final String iconAsset;

  const AppFeature({
    required this.route,
    required this.title,
    this.titleEn = '',
    required this.subtitle,
    required this.iconAsset,
  });

  String titleForLocale(bool isEnglish) =>
      isEnglish && titleEn.isNotEmpty ? titleEn : title;
}

const List<AppFeature> kAppFeatures = [
  AppFeature(
    route: '/assistant',
    title: 'المساعد الذكي',
    titleEn: 'Smart Assistant',
    subtitle: 'Islamic AI',
    iconAsset: 'assets/icons/assistant.png',
  ),
  AppFeature(
    route: '/reminders',
    title: 'الأذان والتذكيرات',
    titleEn: 'Adhan & Reminders',
    subtitle: 'Adhan & Reminders',
    iconAsset: 'assets/icons/prayer.png',
  ),
  AppFeature(
    route: '/best-deeds',
    title: 'أحب الأعمال',
    titleEn: 'Best Deeds',
    subtitle: 'Best Deeds',
    iconAsset: 'assets/icons/best_deeds.png',
  ),
  AppFeature(
    route: '/sunnah',
    title: 'تعالوا نعيش على السنة',
    titleEn: 'Live the Sunnah',
    subtitle: 'Live the Sunnah',
    iconAsset: 'assets/icons/sunnah.png',
  ),
  AppFeature(
    route: '/quran',
    title: 'القرآن الكريم',
    titleEn: 'Holy Qur’an',
    subtitle: 'Quran',
    iconAsset: 'assets/icons/quran.png',
  ),
  AppFeature(
    route: '/qibla',
    title: 'القبلة',
    titleEn: 'Qibla',
    subtitle: 'Qibla',
    iconAsset: 'assets/icons/qibla.png',
  ),
  AppFeature(
    route: '/prayer',
    title: 'أوقات الصلاة',
    titleEn: 'Prayer Times',
    subtitle: 'Prayer Times',
    iconAsset: 'assets/icons/prayer.png',
  ),
  AppFeature(
    route: '/tasbih',
    title: 'المسبحة',
    titleEn: 'Tasbih',
    subtitle: 'Tasbih',
    iconAsset: 'assets/icons/tasbih.png',
  ),
  AppFeature(
    route: '/azkar',
    title: 'أذكار اليوم',
    titleEn: 'Daily Azkar',
    subtitle: 'Daily Azkar',
    iconAsset: 'assets/icons/azkar.png',
  ),
  AppFeature(
    route: '/hadith',
    title: 'الأحاديث',
    titleEn: 'Hadith Library',
    subtitle: 'Hadith',
    iconAsset: 'assets/icons/hadith.png',
  ),
  AppFeature(
    route: '/radio',
    title: 'الإذاعة',
    titleEn: 'Radio',
    subtitle: 'Radio',
    iconAsset: 'assets/icons/radio.png',
  ),
  AppFeature(
    route: '/podcast',
    title: 'البودكاست',
    titleEn: 'Podcast',
    subtitle: 'Podcast',
    iconAsset: 'assets/icons/podcast.png',
  ),
  AppFeature(
    route: '/lectures',
    title: 'المحاضرات',
    titleEn: 'Lectures',
    subtitle: 'Lectures',
    iconAsset: 'assets/icons/lectures.png',
  ),
  AppFeature(
    route: '/books',
    title: 'الكتب',
    titleEn: 'Books',
    subtitle: 'Books',
    iconAsset: 'assets/icons/books.png',
  ),
  AppFeature(
    route: '/videos',
    title: 'الفيديوهات',
    titleEn: 'Videos',
    subtitle: 'Videos',
    iconAsset: 'assets/icons/lectures.png',
  ),
  AppFeature(
    route: '/asma-allah',
    title: 'أسماء الله',
    titleEn: 'Names of Allah',
    subtitle: '99 Names',
    iconAsset: 'assets/icons/asma_allah.png',
  ),
  AppFeature(
    route: '/zakat',
    title: 'الزكاة',
    titleEn: 'Zakat',
    subtitle: 'Zakat',
    iconAsset: 'assets/icons/zakat.png',
  ),
  AppFeature(
    route: '/calendar',
    title: 'التقويم الهجري',
    titleEn: 'Hijri Calendar',
    subtitle: 'Hijri Calendar',
    iconAsset: 'assets/icons/calendar.png',
  ),
  AppFeature(
    route: '/stories',
    title: 'قصص الأنبياء',
    titleEn: 'Prophets’ Stories',
    subtitle: 'Stories',
    iconAsset: 'assets/icons/stories.png',
  ),
  AppFeature(
    route: '/duas',
    title: 'أدعية مختارة',
    titleEn: 'Selected Duas',
    subtitle: 'Duas',
    iconAsset: 'assets/icons/duas.png',
  ),
  AppFeature(
    route: '/muhasaba',
    title: 'محاسبة النفس',
    titleEn: 'Self-Accountability',
    subtitle: 'Muhasaba',
    iconAsset: 'assets/icons/muhasaba.png',
  ),
];

AppFeature? featureByRoute(String route) {
  for (final feature in kAppFeatures) {
    if (feature.route == route) return feature;
  }
  return null;
}

class AppIconOption {
  final String asset;
  final String label;

  const AppIconOption(this.asset, this.label);
}

const List<AppIconOption> kAppIconOptions = [
  AppIconOption('assets/icons/assistant.png', 'المساعد'),
  AppIconOption('assets/icons/best_deeds.png', 'أحب الأعمال'),
  AppIconOption('assets/icons/sunnah.png', 'السنة النبوية'),
  AppIconOption('assets/icons/quran.png', 'القرآن'),
  AppIconOption('assets/icons/qibla.png', 'القبلة'),
  AppIconOption('assets/icons/prayer.png', 'الصلاة'),
  AppIconOption('assets/icons/tasbih.png', 'المسبحة'),
  AppIconOption('assets/icons/azkar.png', 'الأذكار'),
  AppIconOption('assets/icons/hadith.png', 'الأحاديث'),
  AppIconOption('assets/icons/radio.png', 'الإذاعة'),
  AppIconOption('assets/icons/podcast.png', 'البودكاست'),
  AppIconOption('assets/icons/lectures.png', 'المحاضرات'),
  AppIconOption('assets/icons/books.png', 'الكتب'),
  AppIconOption('assets/icons/asma_allah.png', 'أسماء الله'),
  AppIconOption('assets/icons/zakat.png', 'الزكاة'),
  AppIconOption('assets/icons/calendar.png', 'التقويم'),
  AppIconOption('assets/icons/stories.png', 'القصص'),
  AppIconOption('assets/icons/duas.png', 'الأدعية'),
  AppIconOption('assets/icons/muhasaba.png', 'محاسبة النفس'),
  AppIconOption('assets/icons/app_icon.png', 'أيقونة سراج'),
];

/// Validates a global icon override: a bundled icon asset or an uploaded
/// image data URI within the accepted size limit.
String? sanitizeGlobalIconValue(dynamic value) {
  final raw = '${value ?? ''}'.trim();
  if (raw.isEmpty) return null;
  if (raw.startsWith('assets/icons/') &&
      raw.endsWith('.png') &&
      !raw.contains('..')) {
    return raw;
  }
  if (raw.startsWith('data:image/') &&
      raw.contains(';base64,') &&
      raw.length <= 360000) {
    try {
      final decoded = base64Decode(raw.substring(raw.indexOf(',') + 1));
      return decoded.isEmpty ? null : raw;
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// Normal users may only choose from the fixed bundled icon set.
String? sanitizeFixedIconValue(dynamic value) {
  final raw = '${value ?? ''}'.trim();
  if (raw.isEmpty) return null;
  for (final option in kAppIconOptions) {
    if (option.asset == raw) return raw;
  }
  return null;
}

/// Personal accent palettes available per user.
class AccentOption {
  final String label;
  final Color color;

  const AccentOption(this.label, this.color);
}

const List<AccentOption> kAccentOptions = [
  AccentOption('ذهبي', Color(0xFFB8922A)),
  AccentOption('أزرق', Color(0xFF1565A8)),
  AccentOption('أخضر', Color(0xFF2E7D32)),
  AccentOption('تركواز', Color(0xFF00897B)),
  AccentOption('بنفسجي', Color(0xFF6A4C93)),
  AccentOption('وردي', Color(0xFFB3476C)),
  AccentOption('برتقالي', Color(0xFFE38B00)),
  AccentOption('ياقوتي', Color(0xFFC62828)),
  AccentOption('سماوي', Color(0xFF0288D1)),
  AccentOption('فضي', Color(0xFF607D8B)),
  AccentOption('بني دافئ', Color(0xFF6D4C41)),
  AccentOption('نعناعي', Color(0xFF00897B)),
];

const List<String> kThemeModeOptions = ['light', 'dark', 'system'];

const List<String> kInputStyleOptions = ['filled', 'outlined', 'underline'];
const List<String> kBackgroundStyleOptions = ['solid', 'gradient'];

String inputStyleLabel(String style, {bool isEn = false}) {
  switch (style) {
    case 'outlined':
      return isEn ? 'Outlined (transparent)' : 'إطار فقط (شفاف)';
    case 'underline':
      return isEn ? 'Underline' : 'خط سفلي';
    case 'filled':
    default:
      return isEn ? 'Filled fields' : 'حقول مملوءة';
  }
}

String backgroundStyleLabel(String style, {bool isEn = false}) {
  switch (style) {
    case 'gradient':
      return isEn ? 'Color gradient' : 'تدرّج لوني';
    case 'solid':
    default:
      return isEn ? 'Solid color' : 'لون واحد';
  }
}

/// Parses a stored ARGB color value (int or `#RRGGBB` / `#AARRGGBB` string).
int? parseAppearanceColor(dynamic value) {
  if (value == null) return null;
  if (value is int) {
    if (value < 0 || value > 0xFFFFFFFF) return null;
    return value <= 0xFFFFFF ? (0xFF000000 | value) : value;
  }
  final raw = '$value'.trim();
  if (raw.isEmpty) return null;
  if (raw.startsWith('#')) {
    final hex = raw.substring(1);
    if (hex.length == 6) {
      final parsed = int.tryParse('FF$hex', radix: 16);
      return parsed;
    }
    if (hex.length == 8) {
      return int.tryParse(hex, radix: 16);
    }
    return null;
  }
  final parsed = int.tryParse(raw);
  if (parsed == null || parsed < 0 || parsed > 0xFFFFFFFF) return null;
  return parsed <= 0xFFFFFF ? (0xFF000000 | parsed) : parsed;
}

/// Returns the opaque `#RRGGBB` representation used by the color picker.
String appearanceColorHex(int value) {
  final rgb = value & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

Color? appearanceColor(int? value) =>
    value == null ? null : Color(value);

String? validateHeadingFont(dynamic value) {
  final font = '${value ?? ''}'.trim();
  if (font.isEmpty) return null;
  for (final option in kFontFamilyOptions) {
    if (option.id == font) return font;
  }
  return null;
}

String? validateInputStyle(dynamic value) {
  final style = '${value ?? ''}'.trim();
  return kInputStyleOptions.contains(style) ? style : null;
}

String? validateBackgroundStyle(dynamic value) {
  final style = '${value ?? ''}'.trim();
  return kBackgroundStyleOptions.contains(style) ? style : null;
}

String themeModeLabel(String mode, {bool isEn = false}) {
  switch (mode) {
    case 'dark':
      return isEn ? 'Dark' : 'ليلي';
    case 'system':
      return isEn ? 'System' : 'حسب النظام';
    case 'light':
    default:
      return isEn ? 'Light' : 'نهاري';
  }
}

ThemeMode parseThemeMode(String? mode) {
  switch (mode) {
    case 'dark':
      return ThemeMode.dark;
    case 'system':
      return ThemeMode.system;
    case 'light':
    default:
      return ThemeMode.light;
  }
}

String themeModeToId(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.system:
      return 'system';
    case ThemeMode.light:
      return 'light';
  }
}

const List<String> kIconFrameOptions = [
  'none',
  'soft',
  'rounded',
  'glow',
];

String iconFrameLabel(String frame, {bool isEn = false}) {
  switch (frame) {
    case 'soft':
      return isEn ? 'Soft circle' : 'دائرة هادئة';
    case 'rounded':
      return isEn ? 'Bordered square' : 'مربع بحدود';
    case 'glow':
      return isEn ? 'Glow' : 'توهّج';
    case 'none':
    default:
      return isEn ? 'No frame' : 'بدون إطار';
  }
}

/// Global UI configuration edited by admins / users with `manage_ui`.
/// It is synced to every device (icons + globally hidden sections).
class GlobalUiConfig {
  final List<String> hiddenRoutes;
  final Map<String, String> iconOverrides;

  /// Admin-managed global appearance defaults. `null` means "not set by the
  /// admin", so each user's own preference is kept. Once the admin sets a
  /// value (or enables [forceAppearance]), it propagates to every device.
  final String? themeMode;
  final int? paletteIndex;
  final int? accentIndex;
  final String? fontFamily;
  final double? fontScale;
  final String? cornerStyle;
  final bool? reducedMotion;
  final int? iconFrameIndex;
  final bool forceAppearance;

  // Optional custom colors (ARGB ints) and typography/field styling that
  // overwrite the palette-derived values when set by the admin.
  final int? primaryColor;
  final int? accentColor;
  final int? backgroundColor;
  final int? surfaceColor;
  final int? fieldColor;
  final int? textColor;
  final String? headingFontFamily;
  final String? inputStyle;
  final String? backgroundStyle;

  const GlobalUiConfig({
    this.hiddenRoutes = const [],
    this.iconOverrides = const {},
    this.themeMode,
    this.paletteIndex,
    this.accentIndex,
    this.fontFamily,
    this.fontScale,
    this.cornerStyle,
    this.reducedMotion,
    this.iconFrameIndex,
    this.forceAppearance = false,
    this.primaryColor,
    this.accentColor,
    this.backgroundColor,
    this.surfaceColor,
    this.fieldColor,
    this.textColor,
    this.headingFontFamily,
    this.inputStyle,
    this.backgroundStyle,
  });

  bool get hasAppearanceOverride =>
      themeMode != null ||
      paletteIndex != null ||
      accentIndex != null ||
      fontFamily != null ||
      fontScale != null ||
      cornerStyle != null ||
      reducedMotion != null ||
      iconFrameIndex != null ||
      forceAppearance ||
      primaryColor != null ||
      accentColor != null ||
      backgroundColor != null ||
      surfaceColor != null ||
      fieldColor != null ||
      textColor != null ||
      headingFontFamily != null ||
      inputStyle != null ||
      backgroundStyle != null;

  bool isVisible(String route) => !hiddenRoutes.contains(route);

  String iconFor(String route, String fallback) =>
      iconOverrides[route] ?? fallback;

  static String? _validThemeMode(dynamic value) {
    final mode = '${value ?? ''}'.trim();
    return kThemeModeOptions.contains(mode) ? mode : null;
  }

  static int? _validIndex(dynamic value, int length) {
    final parsed = int.tryParse('${value ?? ''}');
    if (parsed == null || parsed < 0 || parsed >= length) return null;
    return parsed;
  }

  static String? _validFont(dynamic value) {
    final font = '${value ?? ''}'.trim();
    for (final option in kFontFamilyOptions) {
      if (option.id == font) return font;
    }
    return null;
  }

  static String? _validCorner(dynamic value) {
    final corner = '${value ?? ''}'.trim();
    for (final option in kCornerStyleOptions) {
      if (option.id == corner) return corner;
    }
    return null;
  }

  static double? _validScale(dynamic value) {
    final parsed = double.tryParse('${value ?? ''}');
    if (parsed == null) return null;
    return parsed.clamp(0.8, 1.5).toDouble();
  }

  GlobalUiConfig copyWith({
    List<String>? hiddenRoutes,
    Map<String, String>? iconOverrides,
    Object? themeMode = _unset,
    Object? paletteIndex = _unset,
    Object? accentIndex = _unset,
    Object? fontFamily = _unset,
    Object? fontScale = _unset,
    Object? cornerStyle = _unset,
    Object? reducedMotion = _unset,
    Object? iconFrameIndex = _unset,
    bool? forceAppearance,
    Object? primaryColor = _unset,
    Object? accentColor = _unset,
    Object? backgroundColor = _unset,
    Object? surfaceColor = _unset,
    Object? fieldColor = _unset,
    Object? textColor = _unset,
    Object? headingFontFamily = _unset,
    Object? inputStyle = _unset,
    Object? backgroundStyle = _unset,
  }) {
    return GlobalUiConfig(
      hiddenRoutes: hiddenRoutes ?? this.hiddenRoutes,
      iconOverrides: iconOverrides ?? this.iconOverrides,
      themeMode: identical(themeMode, _unset)
          ? this.themeMode
          : themeMode as String?,
      paletteIndex: identical(paletteIndex, _unset)
          ? this.paletteIndex
          : paletteIndex as int?,
      accentIndex: identical(accentIndex, _unset)
          ? this.accentIndex
          : accentIndex as int?,
      fontFamily: identical(fontFamily, _unset)
          ? this.fontFamily
          : fontFamily as String?,
      fontScale: identical(fontScale, _unset)
          ? this.fontScale
          : fontScale as double?,
      cornerStyle: identical(cornerStyle, _unset)
          ? this.cornerStyle
          : cornerStyle as String?,
      reducedMotion: identical(reducedMotion, _unset)
          ? this.reducedMotion
          : reducedMotion as bool?,
      iconFrameIndex: identical(iconFrameIndex, _unset)
          ? this.iconFrameIndex
          : iconFrameIndex as int?,
      forceAppearance: forceAppearance ?? this.forceAppearance,
      primaryColor: identical(primaryColor, _unset)
          ? this.primaryColor
          : primaryColor as int?,
      accentColor: identical(accentColor, _unset)
          ? this.accentColor
          : accentColor as int?,
      backgroundColor: identical(backgroundColor, _unset)
          ? this.backgroundColor
          : backgroundColor as int?,
      surfaceColor: identical(surfaceColor, _unset)
          ? this.surfaceColor
          : surfaceColor as int?,
      fieldColor: identical(fieldColor, _unset)
          ? this.fieldColor
          : fieldColor as int?,
      textColor: identical(textColor, _unset)
          ? this.textColor
          : textColor as int?,
      headingFontFamily: identical(headingFontFamily, _unset)
          ? this.headingFontFamily
          : headingFontFamily as String?,
      inputStyle: identical(inputStyle, _unset)
          ? this.inputStyle
          : inputStyle as String?,
      backgroundStyle: identical(backgroundStyle, _unset)
          ? this.backgroundStyle
          : backgroundStyle as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'hiddenRoutes': hiddenRoutes,
        'iconOverrides': iconOverrides,
        if (themeMode != null) 'themeMode': themeMode,
        if (paletteIndex != null) 'paletteIndex': paletteIndex,
        if (accentIndex != null) 'accentIndex': accentIndex,
        if (fontFamily != null) 'fontFamily': fontFamily,
        if (fontScale != null) 'fontScale': fontScale,
        if (cornerStyle != null) 'cornerStyle': cornerStyle,
        if (reducedMotion != null) 'reducedMotion': reducedMotion,
        if (iconFrameIndex != null) 'iconFrameIndex': iconFrameIndex,
        'forceAppearance': forceAppearance,
        if (primaryColor != null) 'primaryColor': primaryColor,
        if (accentColor != null) 'accentColor': accentColor,
        if (backgroundColor != null) 'backgroundColor': backgroundColor,
        if (surfaceColor != null) 'surfaceColor': surfaceColor,
        if (fieldColor != null) 'fieldColor': fieldColor,
        if (textColor != null) 'textColor': textColor,
        if (headingFontFamily != null) 'headingFontFamily': headingFontFamily,
        if (inputStyle != null) 'inputStyle': inputStyle,
        if (backgroundStyle != null) 'backgroundStyle': backgroundStyle,
      };

  factory GlobalUiConfig.fromJson(Map<String, dynamic> json) {
    final hidden = <String>[];
    final rawHidden = json['hiddenRoutes'];
    if (rawHidden is List) {
      for (final item in rawHidden) {
        final route = '$item'.trim();
        if (route.startsWith('/') && !hidden.contains(route)) hidden.add(route);
      }
    }
    final icons = <String, String>{};
    final rawIcons = json['iconOverrides'];
    if (rawIcons is Map) {
      rawIcons.forEach((key, value) {
        final route = '$key'.trim();
        final asset = sanitizeGlobalIconValue(value);
        if (route.startsWith('/') && asset != null) {
          icons[route] = asset;
        }
      });
    }
    return GlobalUiConfig(
      hiddenRoutes: hidden,
      iconOverrides: icons,
      themeMode: _validThemeMode(json['themeMode']),
      paletteIndex: _validIndex(json['paletteIndex'], kColorPaletteOptions.length),
      accentIndex: _validIndex(json['accentIndex'], kAccentOptions.length),
      fontFamily: _validFont(json['fontFamily']),
      fontScale: _validScale(json['fontScale']),
      cornerStyle: _validCorner(json['cornerStyle']),
      reducedMotion: json['reducedMotion'] is bool
          ? json['reducedMotion'] as bool
          : (json['reducedMotion'] == null
              ? null
              : '${json['reducedMotion']}'.toLowerCase() == 'true'),
      iconFrameIndex: _validIndex(json['iconFrameIndex'], kIconFrameOptions.length),
      forceAppearance: json['forceAppearance'] == true ||
          '${json['forceAppearance']}'.toLowerCase() == 'true',
      primaryColor: parseAppearanceColor(json['primaryColor']),
      accentColor: parseAppearanceColor(json['accentColor']),
      backgroundColor: parseAppearanceColor(json['backgroundColor']),
      surfaceColor: parseAppearanceColor(json['surfaceColor']),
      fieldColor: parseAppearanceColor(json['fieldColor']),
      textColor: parseAppearanceColor(json['textColor']),
      headingFontFamily: validateHeadingFont(json['headingFontFamily']),
      inputStyle: validateInputStyle(json['inputStyle']),
      backgroundStyle: validateBackgroundStyle(json['backgroundStyle']),
    );
  }
}

const Object _unset = Object();

/// Personal, per-user interface preferences. Each account (and the guest
/// profile) gets its own independent storage key; one user's changes never
/// affect another user.
class UserUiPrefs {
  final List<String> hiddenRoutes;
  final List<String> featureOrder;

  /// Per-account section icon overrides limited to the fixed bundled icon set.
  final Map<String, String> iconOverrides;
  final int accentIndex;
  final double fontScale;
  final String iconFrame;
  final String themeMode;
  final int paletteIndex;
  final String fontFamily;
  final String cornerStyle;
  final bool reducedMotion;
  final int? primaryColorValue;
  final int? accentColorValue;
  final int? backgroundColorValue;
  final int? surfaceColorValue;
  final int? fieldColorValue;
  final int? textColorValue;
  final String? headingFontFamily;
  final String inputStyle;
  final String backgroundStyle;

  /// When true (default) the user receives the admin's global appearance
  /// settings whenever they exist. Changing any appearance control locally
  /// switches this off so personalization always wins for this account.
  final bool followGlobalAppearance;

  const UserUiPrefs({
    this.hiddenRoutes = const [],
    this.featureOrder = const [],
    this.iconOverrides = const {},
    this.accentIndex = 0,
    this.fontScale = 1.0,
    this.iconFrame = 'none',
    this.themeMode = 'light',
    this.paletteIndex = 0,
    this.fontFamily = 'Amiri',
    this.cornerStyle = 'rounded',
    this.reducedMotion = false,
    this.primaryColorValue,
    this.accentColorValue,
    this.backgroundColorValue,
    this.surfaceColorValue,
    this.fieldColorValue,
    this.textColorValue,
    this.headingFontFamily,
    this.inputStyle = 'filled',
    this.backgroundStyle = 'solid',
    this.followGlobalAppearance = true,
  });

  int get safeAccentIndex =>
      accentIndex >= 0 && accentIndex < kAccentOptions.length ? accentIndex : 0;

  int get safePaletteIndex => paletteIndex >= 0 &&
          paletteIndex < kColorPaletteOptions.length
      ? paletteIndex
      : 0;

  Color get accentColor =>
      appearanceColor(accentColorValue) ?? kAccentOptions[safeAccentIndex].color;

  Color get primaryColor =>
      appearanceColor(primaryColorValue) ??
      kColorPaletteOptions[safePaletteIndex].primary;

  String get safeFontFamily {
    for (final option in kFontFamilyOptions) {
      if (option.id == fontFamily) return option.id;
    }
    return kFontFamilyOptions.first.id;
  }

  String get safeThemeMode =>
      kThemeModeOptions.contains(themeMode) ? themeMode : 'light';

  String get safeInputStyle =>
      kInputStyleOptions.contains(inputStyle) ? inputStyle : 'filled';

  String get safeBackgroundStyle =>
      kBackgroundStyleOptions.contains(backgroundStyle)
          ? backgroundStyle
          : 'solid';

  String get safeHeadingFontFamily =>
      headingFontFamily != null &&
              kFontFamilyOptions.any((o) => o.id == headingFontFamily)
          ? headingFontFamily!
          : safeFontFamily;

  CornerStyleOption get cornerOption {
    for (final option in kCornerStyleOptions) {
      if (option.id == cornerStyle) return option;
    }
    return kCornerStyleOptions.first;
  }

  bool isHidden(String route) => hiddenRoutes.contains(route);

  /// Resolves the section icon for this account: an explicit personal icon
  /// override wins, then the admin's global icon, then the built-in default.
  String iconFor(String route, GlobalUiConfig global, String fallback) =>
      iconOverrides[route] ?? global.iconFor(route, fallback);

  /// Features ordered by the user's preference, filtered by both the global
  /// admin visibility and this user's own hidden list.
  List<AppFeature> orderedFeatures(GlobalUiConfig global) {
    final order = <String>[];
    for (final route in featureOrder) {
      if (featureByRoute(route) != null && !order.contains(route)) {
        order.add(route);
      }
    }
    for (final feature in kAppFeatures) {
      if (!order.contains(feature.route)) order.add(feature.route);
    }
    final result = <AppFeature>[];
    for (final route in order) {
      if (!global.isVisible(route)) continue;
      if (hiddenRoutes.contains(route)) continue;
      final feature = featureByRoute(route);
      if (feature != null) result.add(feature);
    }
    return result;
  }

  List<String> effectiveOrder() {
    final order = <String>[];
    for (final route in featureOrder) {
      if (featureByRoute(route) != null && !order.contains(route)) {
        order.add(route);
      }
    }
    for (final feature in kAppFeatures) {
      if (!order.contains(feature.route)) order.add(feature.route);
    }
    return order;
  }

  UserUiPrefs copyWith({
    List<String>? hiddenRoutes,
    List<String>? featureOrder,
    Map<String, String>? iconOverrides,
    int? accentIndex,
    double? fontScale,
    String? iconFrame,
    String? themeMode,
    int? paletteIndex,
    String? fontFamily,
    String? cornerStyle,
    bool? reducedMotion,
    Object? primaryColor = _unset,
    Object? accentColor = _unset,
    Object? backgroundColor = _unset,
    Object? surfaceColor = _unset,
    Object? fieldColor = _unset,
    Object? textColor = _unset,
    Object? headingFontFamily = _unset,
    String? inputStyle,
    String? backgroundStyle,
    bool? followGlobalAppearance,
  }) {
    return UserUiPrefs(
      hiddenRoutes: hiddenRoutes ?? this.hiddenRoutes,
      featureOrder: featureOrder ?? this.featureOrder,
      iconOverrides: iconOverrides ?? this.iconOverrides,
      accentIndex: accentIndex ?? this.accentIndex,
      fontScale: fontScale ?? this.fontScale,
      iconFrame: iconFrame ?? this.iconFrame,
      themeMode: themeMode ?? this.themeMode,
      paletteIndex: paletteIndex ?? this.paletteIndex,
      fontFamily: fontFamily ?? this.fontFamily,
      cornerStyle: cornerStyle ?? this.cornerStyle,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      primaryColorValue: identical(primaryColor, _unset)
          ? this.primaryColorValue
          : primaryColor as int?,
      accentColorValue: identical(accentColor, _unset)
          ? this.accentColorValue
          : accentColor as int?,
      backgroundColorValue: identical(backgroundColor, _unset)
          ? this.backgroundColorValue
          : backgroundColor as int?,
      surfaceColorValue: identical(surfaceColor, _unset)
          ? this.surfaceColorValue
          : surfaceColor as int?,
      fieldColorValue: identical(fieldColor, _unset)
          ? this.fieldColorValue
          : fieldColor as int?,
      textColorValue: identical(textColor, _unset)
          ? this.textColorValue
          : textColor as int?,
      headingFontFamily: identical(headingFontFamily, _unset)
          ? this.headingFontFamily
          : headingFontFamily as String?,
      inputStyle: inputStyle ?? this.inputStyle,
      backgroundStyle: backgroundStyle ?? this.backgroundStyle,
      followGlobalAppearance:
          followGlobalAppearance ?? this.followGlobalAppearance,
    );
  }

  Map<String, dynamic> toJson() => {
        'hiddenRoutes': hiddenRoutes,
        'featureOrder': featureOrder,
        if (iconOverrides.isNotEmpty) 'iconOverrides': iconOverrides,
        'accentIndex': accentIndex,
        'fontScale': fontScale,
        'iconFrame': iconFrame,
        'themeMode': themeMode,
        'paletteIndex': paletteIndex,
        'fontFamily': fontFamily,
        'cornerStyle': cornerStyle,
        'reducedMotion': reducedMotion,
        'followGlobalAppearance': followGlobalAppearance,
        if (primaryColorValue != null) 'primaryColor': primaryColorValue,
        if (accentColorValue != null) 'accentColor': accentColorValue,
        if (backgroundColorValue != null) 'backgroundColor': backgroundColorValue,
        if (surfaceColorValue != null) 'surfaceColor': surfaceColorValue,
        if (fieldColorValue != null) 'fieldColor': fieldColorValue,
        if (textColorValue != null) 'textColor': textColorValue,
        if (headingFontFamily != null) 'headingFontFamily': headingFontFamily,
        'inputStyle': inputStyle,
        'backgroundStyle': backgroundStyle,
      };

  factory UserUiPrefs.fromJson(Map<String, dynamic> json) {
    final hidden = <String>[];
    final rawHidden = json['hiddenRoutes'];
    if (rawHidden is List) {
      for (final item in rawHidden) {
        final route = '$item'.trim();
        if (route.startsWith('/') && !hidden.contains(route)) hidden.add(route);
      }
    }
    final order = <String>[];
    final rawOrder = json['featureOrder'];
    if (rawOrder is List) {
      for (final item in rawOrder) {
        final route = '$item'.trim();
        if (featureByRoute(route) != null && !order.contains(route)) {
          order.add(route);
        }
      }
    }
    final icons = <String, String>{};
    final rawIcons = json['iconOverrides'];
    if (rawIcons is Map) {
      rawIcons.forEach((key, value) {
        final route = '$key'.trim();
        final asset = sanitizeFixedIconValue(value);
        if (featureByRoute(route) != null && asset != null) {
          icons[route] = asset;
        }
      });
    }
    final accent = int.tryParse('${json['accentIndex'] ?? 0}') ?? 0;
    final scale = double.tryParse('${json['fontScale'] ?? 1.0}') ?? 1.0;
    final frame = '${json['iconFrame'] ?? 'none'}';
    final mode = '${json['themeMode'] ?? 'light'}';
    final palette = int.tryParse('${json['paletteIndex'] ?? 0}') ?? 0;
    final font = '${json['fontFamily'] ?? 'Amiri'}';
    final corner = '${json['cornerStyle'] ?? 'rounded'}';
    final validFont = kFontFamilyOptions.any((o) => o.id == font)
        ? font
        : kFontFamilyOptions.first.id;
    final validCorner = kCornerStyleOptions.any((o) => o.id == corner)
        ? corner
        : kCornerStyleOptions.first.id;
    return UserUiPrefs(
      hiddenRoutes: hidden,
      featureOrder: order,
      iconOverrides: icons,
      accentIndex: accent.clamp(0, kAccentOptions.length - 1),
      fontScale: scale.clamp(0.8, 1.5),
      iconFrame: kIconFrameOptions.contains(frame) ? frame : 'none',
      themeMode: kThemeModeOptions.contains(mode) ? mode : 'light',
      paletteIndex: palette.clamp(0, kColorPaletteOptions.length - 1),
      fontFamily: validFont,
      cornerStyle: validCorner,
      reducedMotion: json['reducedMotion'] == true ||
          '${json['reducedMotion']}'.toLowerCase() == 'true',
      primaryColorValue: parseAppearanceColor(json['primaryColor']),
      accentColorValue: parseAppearanceColor(json['accentColor']),
      backgroundColorValue: parseAppearanceColor(json['backgroundColor']),
      surfaceColorValue: parseAppearanceColor(json['surfaceColor']),
      fieldColorValue: parseAppearanceColor(json['fieldColor']),
      textColorValue: parseAppearanceColor(json['textColor']),
      headingFontFamily: validateHeadingFont(json['headingFontFamily']),
      inputStyle:
          validateInputStyle(json['inputStyle']) ?? 'filled',
      backgroundStyle:
          validateBackgroundStyle(json['backgroundStyle']) ?? 'solid',
      followGlobalAppearance: json.containsKey('followGlobalAppearance')
          ? json['followGlobalAppearance'] != false &&
              '${json['followGlobalAppearance']}'.toLowerCase() != 'false'
          : true,
    );
  }
}

/// The final appearance after merging admin global settings with the user's
/// own preferences. Global fields take effect on every device unless the user
/// opted out (or the admin forces the global appearance).
class EffectiveAppearance {
  final String themeMode;
  final int paletteIndex;
  final int accentIndex;
  final String fontFamily;
  final double fontScale;
  final String cornerStyle;
  final String iconFrame;
  final bool reducedMotion;
  final bool fromGlobal;
  final int? primaryColorValue;
  final int? accentColorValue;
  final int? backgroundColorValue;
  final int? surfaceColorValue;
  final int? fieldColorValue;
  final int? textColorValue;
  final String headingFontFamily;
  final String inputStyle;
  final String backgroundStyle;

  const EffectiveAppearance({
    required this.themeMode,
    required this.paletteIndex,
    required this.accentIndex,
    required this.fontFamily,
    required this.fontScale,
    required this.cornerStyle,
    required this.iconFrame,
    required this.reducedMotion,
    required this.fromGlobal,
    this.primaryColorValue,
    this.accentColorValue,
    this.backgroundColorValue,
    this.surfaceColorValue,
    this.fieldColorValue,
    this.textColorValue,
    this.headingFontFamily = 'Amiri',
    this.inputStyle = 'filled',
    this.backgroundStyle = 'solid',
  });

  Color get primaryColor =>
      appearanceColor(primaryColorValue) ??
      kColorPaletteOptions[paletteIndex].primary;
  Color get accentColor =>
      appearanceColor(accentColorValue) ?? kAccentOptions[accentIndex].color;
  Color? get primaryOverride => appearanceColor(primaryColorValue);
  Color? get accentOverride => appearanceColor(accentColorValue);
  Color? get backgroundOverride => appearanceColor(backgroundColorValue);
  Color? get surfaceOverride => appearanceColor(surfaceColorValue);
  Color? get fieldOverride => appearanceColor(fieldColorValue);
  Color? get textOverride => appearanceColor(textColorValue);
  bool get gradientBackground => backgroundStyle == 'gradient';

  double get radius {
    for (final option in kCornerStyleOptions) {
      if (option.id == cornerStyle) return option.radius;
    }
    return kCornerStyleOptions.first.radius;
  }

  ThemeMode get themeModeValue => parseThemeMode(themeMode);

  factory EffectiveAppearance.resolve(
    UserUiPrefs user,
    GlobalUiConfig global,
  ) {
    final useGlobal = global.forceAppearance || user.followGlobalAppearance;
    final mode = (useGlobal ? global.themeMode : null) ?? user.safeThemeMode;
    final palette =
        (useGlobal ? global.paletteIndex : null) ?? user.safePaletteIndex;
    final accent =
        (useGlobal ? global.accentIndex : null) ?? user.safeAccentIndex;
    final font = (useGlobal ? global.fontFamily : null) ?? user.safeFontFamily;
    final scale = (useGlobal ? global.fontScale : null) ?? user.fontScale;
    final corner = (useGlobal ? global.cornerStyle : null) ?? user.cornerStyle;
    final frameOption = (useGlobal ? global.iconFrameIndex : null);
    final frame = frameOption != null &&
            frameOption >= 0 &&
            frameOption < kIconFrameOptions.length
        ? kIconFrameOptions[frameOption]
        : user.iconFrame;
    final motion =
        (useGlobal ? global.reducedMotion : null) ?? user.reducedMotion;
    final fromGlobal = useGlobal &&
        (global.themeMode != null ||
            global.paletteIndex != null ||
            global.accentIndex != null ||
            global.fontFamily != null ||
            global.fontScale != null ||
            global.cornerStyle != null ||
            global.reducedMotion != null ||
            global.iconFrameIndex != null ||
            global.primaryColor != null ||
            global.accentColor != null ||
            global.backgroundColor != null ||
            global.surfaceColor != null ||
            global.fieldColor != null ||
            global.textColor != null ||
            global.headingFontFamily != null ||
            global.inputStyle != null ||
            global.backgroundStyle != null);
    int? pickColor(int? globalValue, int? userValue) =>
        useGlobal && globalValue != null ? globalValue : userValue;
    final heading = (useGlobal ? global.headingFontFamily : null) ??
        user.headingFontFamily ??
        (kFontFamilyOptions.any((o) => o.id == font)
            ? font
            : kFontFamilyOptions.first.id);
    final validHeading = kFontFamilyOptions.any((o) => o.id == heading)
        ? heading
        : (kFontFamilyOptions.first.id);
    final safeInput = (useGlobal ? global.inputStyle : null) ??
        user.safeInputStyle;
    final safeBackground = (useGlobal ? global.backgroundStyle : null) ??
        user.safeBackgroundStyle;
    return EffectiveAppearance(
      themeMode: kThemeModeOptions.contains(mode) ? mode : 'light',
      paletteIndex: palette.clamp(0, kColorPaletteOptions.length - 1),
      accentIndex: accent.clamp(0, kAccentOptions.length - 1),
      fontFamily: kFontFamilyOptions.any((o) => o.id == font)
          ? font
          : kFontFamilyOptions.first.id,
      fontScale: scale.clamp(0.8, 1.5).toDouble(),
      cornerStyle: kCornerStyleOptions.any((o) => o.id == corner)
          ? corner
          : kCornerStyleOptions.first.id,
      iconFrame: kIconFrameOptions.contains(frame) ? frame : 'none',
      reducedMotion: motion,
      fromGlobal: fromGlobal,
      primaryColorValue:
          pickColor(global.primaryColor, user.primaryColorValue),
      accentColorValue:
          pickColor(global.accentColor, user.accentColorValue),
      backgroundColorValue:
          pickColor(global.backgroundColor, user.backgroundColorValue),
      surfaceColorValue:
          pickColor(global.surfaceColor, user.surfaceColorValue),
      fieldColorValue: pickColor(global.fieldColor, user.fieldColorValue),
      textColorValue: pickColor(global.textColor, user.textColorValue),
      headingFontFamily: validHeading,
      inputStyle:
          kInputStyleOptions.contains(safeInput) ? safeInput : 'filled',
      backgroundStyle: kBackgroundStyleOptions.contains(safeBackground)
          ? safeBackground
          : 'solid',
    );
  }
}
