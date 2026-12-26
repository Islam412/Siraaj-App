import 'package:flutter/material.dart';

/// A section entry shown on the home screen. The catalog is centralized so the
/// home screen, per-user personalization and the admin UI config all agree on
/// routes, titles and default icons.
class AppFeature {
  final String route;
  final String title;
  final String subtitle;
  final String iconAsset;

  const AppFeature({
    required this.route,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
  });
}

const List<AppFeature> kAppFeatures = [
  AppFeature(
    route: '/assistant',
    title: 'المساعد الذكي',
    subtitle: 'Islamic AI',
    iconAsset: 'assets/icons/assistant.png',
  ),
  AppFeature(
    route: '/reminders',
    title: 'الأذان والتذكيرات',
    subtitle: 'Adhan & Reminders',
    iconAsset: 'assets/icons/prayer.png',
  ),
  AppFeature(
    route: '/quran',
    title: 'القرآن الكريم',
    subtitle: 'Quran',
    iconAsset: 'assets/icons/quran.png',
  ),
  AppFeature(
    route: '/qibla',
    title: 'القبلة',
    subtitle: 'Qibla',
    iconAsset: 'assets/icons/qibla.png',
  ),
  AppFeature(
    route: '/prayer',
    title: 'أوقات الصلاة',
    subtitle: 'Prayer Times',
    iconAsset: 'assets/icons/prayer.png',
  ),
  AppFeature(
    route: '/tasbih',
    title: 'المسبحة',
    subtitle: 'Tasbih',
    iconAsset: 'assets/icons/tasbih.png',
  ),
  AppFeature(
    route: '/azkar',
    title: 'أذكار اليوم',
    subtitle: 'Daily Azkar',
    iconAsset: 'assets/icons/azkar.png',
  ),
  AppFeature(
    route: '/hadith',
    title: 'الأحاديث',
    subtitle: 'Hadith',
    iconAsset: 'assets/icons/hadith.png',
  ),
  AppFeature(
    route: '/radio',
    title: 'الإذاعة',
    subtitle: 'Radio',
    iconAsset: 'assets/icons/radio.png',
  ),
  AppFeature(
    route: '/podcast',
    title: 'البودكاست',
    subtitle: 'Podcast',
    iconAsset: 'assets/icons/podcast.png',
  ),
  AppFeature(
    route: '/lectures',
    title: 'المحاضرات',
    subtitle: 'Lectures',
    iconAsset: 'assets/icons/lectures.png',
  ),
  AppFeature(
    route: '/books',
    title: 'الكتب',
    subtitle: 'Books',
    iconAsset: 'assets/icons/books.png',
  ),
  AppFeature(
    route: '/asma-allah',
    title: 'أسماء الله',
    subtitle: '99 Names',
    iconAsset: 'assets/icons/asma_allah.png',
  ),
  AppFeature(
    route: '/zakat',
    title: 'الزكاة',
    subtitle: 'Zakat',
    iconAsset: 'assets/icons/zakat.png',
  ),
  AppFeature(
    route: '/calendar',
    title: 'التقويم الهجري',
    subtitle: 'Hijri Calendar',
    iconAsset: 'assets/icons/calendar.png',
  ),
  AppFeature(
    route: '/stories',
    title: 'قصص الأنبياء',
    subtitle: 'Stories',
    iconAsset: 'assets/icons/stories.png',
  ),
  AppFeature(
    route: '/duas',
    title: 'أدعية مختارة',
    subtitle: 'Duas',
    iconAsset: 'assets/icons/duas.png',
  ),
  AppFeature(
    route: '/muhasaba',
    title: 'محاسبة النفس',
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
];

const List<String> kIconFrameOptions = [
  'none',
  'soft',
  'rounded',
  'glow',
];

String iconFrameLabel(String frame) {
  switch (frame) {
    case 'soft':
      return 'دائرة هادئة';
    case 'rounded':
      return 'مربع بحدود';
    case 'glow':
      return 'توهّج';
    case 'none':
    default:
      return 'بدون إطار';
  }
}

/// Global UI configuration edited by admins / users with `manage_ui`.
/// It is synced to every device (icons + globally hidden sections).
class GlobalUiConfig {
  final List<String> hiddenRoutes;
  final Map<String, String> iconOverrides;

  const GlobalUiConfig({
    this.hiddenRoutes = const [],
    this.iconOverrides = const {},
  });

  bool isVisible(String route) => !hiddenRoutes.contains(route);

  String iconFor(String route, String fallback) =>
      iconOverrides[route] ?? fallback;

  GlobalUiConfig copyWith({
    List<String>? hiddenRoutes,
    Map<String, String>? iconOverrides,
  }) {
    return GlobalUiConfig(
      hiddenRoutes: hiddenRoutes ?? this.hiddenRoutes,
      iconOverrides: iconOverrides ?? this.iconOverrides,
    );
  }

  Map<String, dynamic> toJson() => {
        'hiddenRoutes': hiddenRoutes,
        'iconOverrides': iconOverrides,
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
        final asset = '$value'.trim();
        if (route.startsWith('/') && asset.isNotEmpty) {
          icons[route] = asset;
        }
      });
    }
    return GlobalUiConfig(hiddenRoutes: hidden, iconOverrides: icons);
  }
}

/// Personal, per-user interface preferences. Each account (and the guest
/// profile) gets its own independent storage key; one user's changes never
/// affect another user.
class UserUiPrefs {
  final List<String> hiddenRoutes;
  final List<String> featureOrder;
  final int accentIndex;
  final double fontScale;
  final String iconFrame;

  const UserUiPrefs({
    this.hiddenRoutes = const [],
    this.featureOrder = const [],
    this.accentIndex = 0,
    this.fontScale = 1.0,
    this.iconFrame = 'none',
  });

  int get safeAccentIndex =>
      accentIndex >= 0 && accentIndex < kAccentOptions.length ? accentIndex : 0;

  Color get accentColor => kAccentOptions[safeAccentIndex].color;

  bool isHidden(String route) => hiddenRoutes.contains(route);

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
    int? accentIndex,
    double? fontScale,
    String? iconFrame,
  }) {
    return UserUiPrefs(
      hiddenRoutes: hiddenRoutes ?? this.hiddenRoutes,
      featureOrder: featureOrder ?? this.featureOrder,
      accentIndex: accentIndex ?? this.accentIndex,
      fontScale: fontScale ?? this.fontScale,
      iconFrame: iconFrame ?? this.iconFrame,
    );
  }

  Map<String, dynamic> toJson() => {
        'hiddenRoutes': hiddenRoutes,
        'featureOrder': featureOrder,
        'accentIndex': accentIndex,
        'fontScale': fontScale,
        'iconFrame': iconFrame,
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
    final accent = int.tryParse('${json['accentIndex'] ?? 0}') ?? 0;
    final scale = double.tryParse('${json['fontScale'] ?? 1.0}') ?? 1.0;
    final frame = '${json['iconFrame'] ?? 'none'}';
    return UserUiPrefs(
      hiddenRoutes: hidden,
      featureOrder: order,
      accentIndex: accent.clamp(0, kAccentOptions.length - 1),
      fontScale: scale.clamp(0.85, 1.4),
      iconFrame: kIconFrameOptions.contains(frame) ? frame : 'none',
    );
  }
}
