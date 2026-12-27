import 'dart:convert';

class ReminderSound {
  final String id;
  final String label;
  final String asset;
  final String? androidRaw;

  const ReminderSound({
    required this.id,
    required this.label,
    required this.asset,
    this.androidRaw,
  });

  static const List<ReminderSound> all = [
    ReminderSound(
      id: 'chime_soft',
      label: 'نغمة هادئة',
      asset: 'assets/audio/tones/chime_soft.wav',
      androidRaw: 'chime_soft',
    ),
    ReminderSound(
      id: 'chime_golden',
      label: 'نغمة ذهبية',
      asset: 'assets/audio/tones/chime_golden.wav',
      androidRaw: 'chime_golden',
    ),
    ReminderSound(
      id: 'chime_warm',
      label: 'نغمة دافئة',
      asset: 'assets/audio/tones/chime_warm.wav',
      androidRaw: 'chime_warm',
    ),
    ReminderSound(
      id: 'chime_calm',
      label: 'نغمة ساكنة',
      asset: 'assets/audio/tones/chime_calm.wav',
      androidRaw: 'chime_calm',
    ),
    ReminderSound(
      id: 'salawat_voice',
      label: 'صوت الصلاة على النبي ﷺ',
      asset: 'assets/audio/adhan/salawat_muhammad.mp3',
      androidRaw: 'salawat_muhammad',
    ),
    ReminderSound(
      id: 'adhan',
      label: 'الأذان الكامل (عقيق)',
      asset: 'assets/audio/adhan/adhan_aaqib.mp3',
      androidRaw: 'adhan',
    ),
    ReminderSound(
      id: 'adhan_short',
      label: 'أذان مختصر',
      asset: 'assets/audio/adhan/adhan_short.mp3',
      androidRaw: 'adhan_short',
    ),
    ReminderSound(
      id: 'adhan_calm',
      label: 'أذان هادئ',
      asset: 'assets/audio/adhan/adhan_calm.mp3',
      androidRaw: 'adhan_calm',
    ),
    ReminderSound(
      id: 'adhan_clear',
      label: 'أذان واضح',
      asset: 'assets/audio/adhan/adhan_clear.mp3',
      androidRaw: 'adhan_clear',
    ),
    ReminderSound(
      id: 'tick_soft',
      label: 'نقرة ناعمة',
      asset: 'assets/audio/tones/tick_soft.wav',
      androidRaw: 'tick_soft',
    ),
    ReminderSound(
      id: 'tick_wood',
      label: 'نقرة خشبية',
      asset: 'assets/audio/tones/tick_wood.wav',
      androidRaw: 'tick_wood',
    ),
    ReminderSound(
      id: 'tick_click',
      label: 'نقرة سريعة',
      asset: 'assets/audio/tones/tick_click.wav',
      androidRaw: 'tick_click',
    ),
    ReminderSound(
      id: 'tick_bell',
      label: 'جرس لطيف',
      asset: 'assets/audio/tones/tick_bell.wav',
      androidRaw: 'tick_bell',
    ),
    ReminderSound(
      id: 'tick_drop',
      label: 'قطرة ماء',
      asset: 'assets/audio/tones/tick_drop.wav',
      androidRaw: 'tick_drop',
    ),
    ReminderSound(
      id: 'tick_deep',
      label: 'نبضة عميقة',
      asset: 'assets/audio/tones/tick_deep.wav',
      androidRaw: 'tick_deep',
    ),
  ];

  static const List<String> adhanIds = [
    'adhan',
    'adhan_short',
    'adhan_calm',
    'adhan_clear',
    'salawat_voice',
  ];

  static List<ReminderSound> get adhanSounds =>
      all.where((s) => adhanIds.contains(s.id)).toList();

  static ReminderSound byId(String? id) {
    for (final sound in all) {
      if (sound.id == id) return sound;
    }
    return all.first;
  }
}

/// Short selectable sounds played while counting tasbih/azkar.
class CounterSound {
  final String id;
  final String label;
  final String asset;
  final String? androidRaw;

  const CounterSound({
    required this.id,
    required this.label,
    required this.asset,
    this.androidRaw,
  });

  static const List<CounterSound> all = [
    CounterSound(
      id: 'tick_soft',
      label: 'نقرة ناعمة',
      asset: 'assets/audio/tones/tick_soft.wav',
      androidRaw: 'tick_soft',
    ),
    CounterSound(
      id: 'tick_wood',
      label: 'نقرة خشبية',
      asset: 'assets/audio/tones/tick_wood.wav',
      androidRaw: 'tick_wood',
    ),
    CounterSound(
      id: 'tick_click',
      label: 'نقرة سريعة',
      asset: 'assets/audio/tones/tick_click.wav',
      androidRaw: 'tick_click',
    ),
    CounterSound(
      id: 'tick_bell',
      label: 'جرس لطيف',
      asset: 'assets/audio/tones/tick_bell.wav',
      androidRaw: 'tick_bell',
    ),
    CounterSound(
      id: 'tick_drop',
      label: 'قطرة ماء',
      asset: 'assets/audio/tones/tick_drop.wav',
      androidRaw: 'tick_drop',
    ),
    CounterSound(
      id: 'tick_deep',
      label: 'نبضة عميقة',
      asset: 'assets/audio/tones/tick_deep.wav',
      androidRaw: 'tick_deep',
    ),
    CounterSound(
      id: 'chime_soft',
      label: 'نغمة هادئة',
      asset: 'assets/audio/tones/chime_soft.wav',
      androidRaw: 'chime_soft',
    ),
    CounterSound(
      id: 'none',
      label: 'بدون صوت',
      asset: '',
    ),
  ];

  static CounterSound byId(String? id) {
    for (final sound in all) {
      if (sound.id == id) return sound;
    }
    return all.first;
  }
}

class CustomReminder {
  final String id;
  final String text;
  final int intervalMinutes;
  final String soundId;
  final bool enabled;
  final String createdAt;

  const CustomReminder({
    required this.id,
    required this.text,
    required this.intervalMinutes,
    required this.soundId,
    required this.enabled,
    required this.createdAt,
  });

  CustomReminder copyWith({
    String? text,
    int? intervalMinutes,
    String? soundId,
    bool? enabled,
  }) {
    return CustomReminder(
      id: id,
      text: text ?? this.text,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      soundId: soundId ?? this.soundId,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'intervalMinutes': intervalMinutes,
        'soundId': soundId,
        'enabled': enabled,
        'createdAt': createdAt,
      };

  factory CustomReminder.fromJson(Map<String, dynamic> json) => CustomReminder(
        id: '${json['id'] ?? ''}',
        text: '${json['text'] ?? ''}',
        intervalMinutes: (int.tryParse('${json['intervalMinutes'] ?? 60}') ?? 60)
            .clamp(1, 1440),
        soundId: '${json['soundId'] ?? 'chime_golden'}',
        enabled: json['enabled'] != false,
        createdAt: '${json['createdAt'] ?? ''}',
      );
}

List<CustomReminder> decodeCustomReminders(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final list = jsonDecode(raw) as List;
    return list
        .whereType<Map>()
        .map((e) => CustomReminder.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  } catch (_) {
    return const [];
  }
}

const List<String> kPrayerKeys = [
  'Fajr',
  'Dhuhr',
  'Asr',
  'Maghrib',
  'Isha',
];

const Map<String, String> kPrayerArabicNames = {
  'Fajr': 'الفجر',
  'Dhuhr': 'الظهر',
  'Asr': 'العصر',
  'Maghrib': 'المغرب',
  'Isha': 'العشاء',
};

const List<int> kIntervalOptions = [
  1,
  2,
  3,
  5,
  10,
  15,
  30,
  60,
  120,
  180,
  240,
  360,
  720,
];

/// Full reminders/adhan configuration persisted locally on each device.
class RemindersState {
  final bool initialized;
  final bool adhanEnabled;
  final String adhanSoundId;
  final List<String> enabledPrayers;
  final List<CustomReminder> customReminders;

  const RemindersState({
    this.initialized = false,
    this.adhanEnabled = false,
    this.adhanSoundId = 'adhan',
    this.enabledPrayers = const ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'],
    this.customReminders = const [],
  });

  RemindersState copyWith({
    bool? initialized,
    bool? adhanEnabled,
    String? adhanSoundId,
    List<String>? enabledPrayers,
    List<CustomReminder>? customReminders,
  }) {
    return RemindersState(
      initialized: initialized ?? this.initialized,
      adhanEnabled: adhanEnabled ?? this.adhanEnabled,
      adhanSoundId: adhanSoundId ?? this.adhanSoundId,
      enabledPrayers: enabledPrayers ?? this.enabledPrayers,
      customReminders: customReminders ?? this.customReminders,
    );
  }

  bool prayerEnabled(String prayer) => enabledPrayers.contains(prayer);

  int get enabledCustomCount =>
      customReminders.where((r) => r.enabled).length;
}

String formatIntervalArabic(int minutes) {
  if (minutes < 60) return 'كل $minutes دقيقة';
  if (minutes == 60) return 'كل ساعة';
  if (minutes == 120) return 'كل ساعتين';
  if (minutes % 60 == 0) {
    final h = minutes ~/ 60;
    if (h <= 10) return 'كل $h ساعات';
    return 'كل $h ساعة';
  }
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return 'كل $h ساعة و$m دقيقة';
}
