import 'package:flutter/material.dart';

/// SharedPreferences key used to persist the selected UI language.
const String kLocalePrefsKey = 'siraaj_locale_v1';

/// Supported UI languages. Arabic is the default (RTL).
const List<Locale> kAppSupportedLocales = [Locale('ar'), Locale('en')];

bool isEnglishLanguageCode(String? code) => code == 'en';

bool isEnglishLocale(Locale? locale) => locale?.languageCode == 'en';

String localizedValue(Locale? locale, String ar, String en) {
  return isEnglishLocale(locale) ? en : ar;
}

/// Screen titles that are passed to [ResponsiveAppBarTitle]. They are mapped
/// centrally so every screen app bar follows the in-app language toggle.
const Map<String, String> _kScreenTitleTranslations = {
  'لوحة التحكم': 'Admin Dashboard',
  'أسماء الله الحسنى': 'Names of Allah',
  'المساعد الذكي': 'Smart Assistant',
  'أحب الأعمال إلى الله': 'Best Deeds to Allah',
  'المكتبة': 'Library',
  'التقويم': 'Hijri Calendar',
  'الأدعية المختارة': 'Selected Duas',
  'فضائل السور': 'Virtues of Surahs',
  'المحاضرات والدروس': 'Lectures & Lessons',
  'محاسبة النفس': 'Self-Accountability',
  'البودكاست والتلاوات': 'Podcast & Recitations',
  'أوقات الصلاة': 'Prayer Times',
  'اتجاه القبلة': 'Qibla Direction',
  'التسميع الصوتي': 'Audio Recitation Test',
  'التسميع الذكي': 'Smart Memorization',
  'قراءة القرآن': 'Read the Qur’an',
  'استماع وتسميع القرآن': 'Listen & Recite Qur’an',
  'متابعة القرآن': 'Qur’an Tracker',
  'إذاعة القرآن الكريم': 'Qur’an Radio',
  'الأذان والتذكيرات': 'Adhan & Reminders',
  'تخصيص الواجهة': 'Appearance Studio',
  'قصص الأنبياء والأبطال': 'Stories of the Prophets',
  'تعالوا نعيش على السنة': 'Live the Sunnah',
  'المزامنة والحساب': 'Sync & Account',
  'التفسير': 'Tafsir',
  'أحكام التجويد': 'Tajweed Rules',
  'المسبحة': 'Tasbih',
  'الفيديوهات': 'Videos',
  'الزكاة والصدقات': 'Zakat & Sadaqah',
  'أذكار اليوم': 'Daily Azkar',
  'الأحاديث': 'Hadith Library',
  'القرآن الكريم': 'Holy Qur’an',
  'تواصل مع المطور': 'Contact Developer',
  'المحاضرات': 'Lectures',
  'الكتب': 'Books',
  'الراديو': 'Radio',
  'الإذاعة': 'Radio',
};

const Map<String, String> _kPaletteLabelTranslations = {
  'أزرق ملكي': 'Royal Blue',
  'زمردي': 'Emerald',
  'أزرق ليلي': 'Midnight Blue',
  'بنفسجي': 'Violet',
  'عنابي': 'Burgundy',
  'تركوازي': 'Turquoise',
  'رمادي فاخر': 'Luxury Gray',
  'برتقالي دافئ': 'Warm Orange',
  'زيتوني': 'Olive',
  'نيلي': 'Indigo',
};

const Map<String, String> _kAccentLabelTranslations = {
  'ذهبي': 'Gold',
  'أزرق': 'Blue',
  'أخضر': 'Green',
  'تركواز': 'Turquoise',
  'بنفسجي': 'Purple',
  'وردي': 'Pink',
  'برتقالي': 'Orange',
  'ياقوتي': 'Ruby',
  'سماوي': 'Sky Blue',
  'فضي': 'Silver',
  'بني دافئ': 'Warm Brown',
  'نعناعي': 'Mint',
};

const Map<String, String> _kFontLabelTranslations = {
  'أميري (كلاسيكي)': 'Amiri (Classic)',
  'نسخ (واضح)': 'Naskh (Clear)',
  'نسخ عصري': 'Modern Naskh',
  'كوفي': 'Kufi',
};

const Map<String, String> _kCornerLabelTranslations = {
  'حواف دائرية': 'Rounded corners',
  'حواف ناعمة': 'Soft corners',
  'حواف حادة': 'Sharp corners',
  'حواف كبسولية': 'Pill corners',
};

String localizedScreenTitle(String title, bool isEnglish) {
  if (!isEnglish) return title;
  return _kScreenTitleTranslations[title] ?? title;
}

/// Lightweight localization helper for Arabic/English. Religious content
/// itself stays in its original Arabic; UI chrome switches with the toggle.
class AppL10n {
  final bool isEnglish;

  const AppL10n(this.isEnglish);

  factory AppL10n.of(BuildContext context) =>
      AppL10n(context.isEnglish);

  bool get isArabic => !isEnglish;

  String t(String ar, String en) => isEnglish ? en : ar;

  String screenTitle(String ar) => localizedScreenTitle(ar, isEnglish);

  String paletteLabel(String ar) => t(ar, _kPaletteLabelTranslations[ar] ?? ar);

  String accentLabel(String ar) => t(ar, _kAccentLabelTranslations[ar] ?? ar);

  String fontLabel(String ar) => t(ar, _kFontLabelTranslations[ar] ?? ar);

  String cornerLabel(String ar) => t(ar, _kCornerLabelTranslations[ar] ?? ar);
}

extension AppL10nContext on BuildContext {
  Locale? get _resolvedLocale => Localizations.maybeLocaleOf(this);

  bool get isEnglish => isEnglishLocale(_resolvedLocale);

  AppL10n get l10n => AppL10n(isEnglish);

  String tr(String ar, String en) => localizedValue(_resolvedLocale, ar, en);
}
