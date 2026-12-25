import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notifications/notification_service.dart';
import '../../../core/providers/prayer_providers.dart';
import '../models/reminder_models.dart';

class RemindersNotifier extends StateNotifier<RemindersState> {
  RemindersNotifier(this._ref) : super(const RemindersState()) {
    _load();
  }

  final Ref _ref;

  static const String _adhanEnabledKey = 'siraaj_reminders_adhan_enabled_v1';
  static const String _adhanSoundKey = 'siraaj_reminders_adhan_sound_v1';
  static const String _enabledPrayersKey =
      'siraaj_reminders_enabled_prayers_v1';
  static const String _customKey = 'siraaj_reminders_custom_v1';
  static const String _seededKey = 'siraaj_reminders_seeded_v1';

  Timer? _rescheduleDebounce;
  Timer? _inAppTimer;
  final Map<String, DateTime> _nextCustomDue = {};
  final Map<String, DateTime> _lastAdhanShown = {};
  bool _disposed = false;

  bool get _usesInAppEngine =>
      !NotificationService.instance.supportsNativeScheduling;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final adhanEnabled = prefs.getBool(_adhanEnabledKey) ?? false;
    final adhanSound = prefs.getString(_adhanSoundKey) ?? 'adhan';
    final rawPrayers = prefs.getStringList(_enabledPrayersKey);
    final enabledPrayers = (rawPrayers == null || rawPrayers.isEmpty)
        ? List<String>.from(kPrayerKeys)
        : rawPrayers.where((p) => kPrayerKeys.contains(p)).toList();
    var custom = decodeCustomReminders(prefs.getString(_customKey));
    final seeded = prefs.getBool(_seededKey) ?? false;

    if (!seeded) {
      // Friendly default: Salawat reminder ready to toggle on (disabled by
      // default so the app never starts notifying unexpectedly).
      if (!custom.any((r) => r.id == 'preset_salawat')) {
        custom = [
          CustomReminder(
            id: 'preset_salawat',
            text: 'اللهم صل وسلم على نبينا محمد ﷺ',
            intervalMinutes: 60,
            soundId: 'salawat_voice',
            enabled: false,
            createdAt: DateTime.now().toIso8601String(),
          ),
          ...custom,
        ];
      }
      await prefs.setBool(_seededKey, true);
    }

    if (_disposed) return;
    state = RemindersState(
      initialized: true,
      adhanEnabled: adhanEnabled,
      adhanSoundId: adhanSound,
      enabledPrayers: enabledPrayers,
      customReminders: custom,
    );
    await _persist();
    await _rescheduleNative();
    _configureInAppEngine();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_adhanEnabledKey, state.adhanEnabled);
    await prefs.setString(_adhanSoundKey, state.adhanSoundId);
    await prefs.setStringList(_enabledPrayersKey, state.enabledPrayers);
    await prefs.setString(
      _customKey,
      jsonEncode(state.customReminders.map((r) => r.toJson()).toList()),
    );
    await prefs.setBool(_seededKey, true);
  }

  Future<void> _rescheduleNative() async {
    if (!state.initialized) return;
    if (!NotificationService.instance.supportsNativeScheduling) return;
    try {
      final prayer = _ref.read(prayerProvider);
      await NotificationService.instance.reschedule(
        settings: state,
        prayer: prayer,
      );
    } catch (_) {
      // Reminders must never break the app.
    }
  }

  Future<void> _saveAndApply() async {
    await _persist();
    if (_disposed) return;
    await _rescheduleNative();
    _configureInAppEngine();
  }

  /// Called by the app when prayer times/location change.
  void onPrayerChanged(PrayerState prayer) {
    if (_disposed || !state.initialized || !state.adhanEnabled) return;
    _rescheduleDebounce?.cancel();
    _rescheduleDebounce = Timer(const Duration(seconds: 2), () {
      if (_disposed) return;
      if (NotificationService.instance.supportsNativeScheduling) {
        unawaited(
          NotificationService.instance.reschedule(
            settings: state,
            prayer: prayer,
          ),
        );
      } else {
        _configureInAppEngine();
      }
    });
  }

  /// Re-applies schedules (safe to call on app resume).
  Future<void> refreshSchedule() async {
    if (!state.initialized) return;
    await _rescheduleNative();
    _configureInAppEngine();
  }

  Future<bool> setAdhanEnabled(bool enabled) async {
    var granted = true;
    if (enabled) {
      granted = await NotificationService.instance
          .requestPermissions(exactAlarms: true);
    }
    if (_disposed) return false;
    state = state.copyWith(adhanEnabled: enabled);
    await _saveAndApply();
    return granted;
  }

  Future<void> setAdhanSound(String soundId) async {
    state = state.copyWith(adhanSoundId: soundId);
    await _saveAndApply();
  }

  Future<void> togglePrayer(String prayerKey) async {
    if (!kPrayerKeys.contains(prayerKey)) return;
    final next = List<String>.from(state.enabledPrayers);
    if (next.contains(prayerKey)) {
      next.remove(prayerKey);
    } else {
      next.add(prayerKey);
      next.sort(
        (a, b) => kPrayerKeys.indexOf(a).compareTo(kPrayerKeys.indexOf(b)),
      );
    }
    state = state.copyWith(enabledPrayers: next);
    await _saveAndApply();
  }

  Future<CustomReminder> addCustomReminder({
    required String text,
    required int intervalMinutes,
    required String soundId,
    bool enabled = true,
  }) async {
    if (enabled) {
      await NotificationService.instance.requestPermissions();
    }
    final reminder = CustomReminder(
      id: 'cr_${DateTime.now().microsecondsSinceEpoch}',
      text: text.trim(),
      intervalMinutes: intervalMinutes.clamp(1, 1440),
      soundId: ReminderSound.byId(soundId).id,
      enabled: enabled,
      createdAt: DateTime.now().toIso8601String(),
    );
    if (_disposed) return reminder;
    state = state.copyWith(
      customReminders: [...state.customReminders, reminder],
    );
    _nextCustomDue[reminder.id] = DateTime.now()
        .add(Duration(minutes: reminder.intervalMinutes));
    await _saveAndApply();
    return reminder;
  }

  Future<void> updateCustomReminder(
    String id, {
    String? text,
    int? intervalMinutes,
    String? soundId,
    bool? enabled,
  }) async {
    if (enabled == true) {
      await NotificationService.instance.requestPermissions();
    }
    if (_disposed) return;
    final next = state.customReminders.map((r) {
      if (r.id != id) return r;
      return r.copyWith(
        text: text?.trim() ?? r.text,
        intervalMinutes: intervalMinutes?.clamp(1, 1440) ?? r.intervalMinutes,
        soundId: soundId == null ? r.soundId : ReminderSound.byId(soundId).id,
        enabled: enabled ?? r.enabled,
      );
    }).toList();
    state = state.copyWith(customReminders: next);
    final updated = next.where((r) => r.id == id).toList();
    if (updated.isNotEmpty && updated.first.enabled) {
      _nextCustomDue[id] = DateTime.now()
          .add(Duration(minutes: updated.first.intervalMinutes));
    } else {
      _nextCustomDue.remove(id);
    }
    await _saveAndApply();
  }

  Future<void> toggleCustomReminder(String id, bool enabled) async {
    if (enabled) {
      await NotificationService.instance.requestPermissions();
    }
    if (_disposed) return;
    final next = state.customReminders
        .map((r) => r.id == id ? r.copyWith(enabled: enabled) : r)
        .toList();
    state = state.copyWith(customReminders: next);
    final target = next.where((r) => r.id == id).toList();
    if (target.isNotEmpty && enabled) {
      _nextCustomDue[id] = DateTime.now()
          .add(Duration(minutes: target.first.intervalMinutes));
    } else {
      _nextCustomDue.remove(id);
    }
    await _saveAndApply();
  }

  Future<void> deleteCustomReminder(String id) async {
    if (_disposed) return;
    state = state.copyWith(
      customReminders:
          state.customReminders.where((r) => r.id != id).toList(),
    );
    _nextCustomDue.remove(id);
    await _saveAndApply();
  }

  // ---------------------------------------------------------------------------
  // In-app reminder engine for web/desktop (native scheduling unavailable).
  // ---------------------------------------------------------------------------

  void _configureInAppEngine() {
    if (_disposed) return;
    _inAppTimer?.cancel();
    _inAppTimer = null;
    if (!_usesInAppEngine || !state.initialized) return;

    final activeIds = state.customReminders
        .where((r) => r.enabled)
        .map((r) => r.id)
        .toSet();
    _nextCustomDue.removeWhere((id, _) => !activeIds.contains(id));
    for (final reminder in state.customReminders) {
      if (!reminder.enabled) continue;
      _nextCustomDue.putIfAbsent(
        reminder.id,
        () => DateTime.now().add(Duration(minutes: reminder.intervalMinutes)),
      );
    }
    _inAppTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _inAppTick(),
    );
  }

  void _inAppTick() {
    if (_disposed || !state.initialized) return;
    final now = DateTime.now();

    for (final reminder in state.customReminders) {
      if (!reminder.enabled || reminder.text.trim().isEmpty) continue;
      final due = _nextCustomDue[reminder.id] ??
          now.add(Duration(minutes: reminder.intervalMinutes));
      if (!now.isBefore(due)) {
        NotificationService.instance.showInApp(
          title: reminder.text.contains('صل') || reminder.text.contains('صلى')
              ? 'تذكير بالصلاة على النبي ﷺ'
              : 'تذكير بذكر',
          body: reminder.text,
        );
        _nextCustomDue[reminder.id] =
            now.add(Duration(minutes: reminder.intervalMinutes));
      }
    }

    if (!state.adhanEnabled) return;
    try {
      final prayer = _ref.read(prayerProvider);
      if (!prayer.hasLocation || prayer.times.isEmpty) return;
      for (final key in state.enabledPrayers) {
        final time = prayer.times[key];
        if (time == null) continue;
        final diff = now.difference(time);
        if (diff.isNegative || diff > const Duration(seconds: 45)) continue;
        final last = _lastAdhanShown[key];
        if (last != null &&
            last.year == time.year &&
            last.month == time.month &&
            last.day == time.day) {
          continue;
        }
        _lastAdhanShown[key] = time;
        NotificationService.instance.showInApp(
          title: 'حان وقت صلاة ${kPrayerArabicNames[key] ?? key}',
          body: 'حيّ على الصلاة، حيّ على الفلاح — تقبّل الله منك.',
        );
      }
    } catch (_) {
      // Ignore while prayer provider is still loading.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _rescheduleDebounce?.cancel();
    _inAppTimer?.cancel();
    super.dispose();
  }
}

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, RemindersState>((ref) {
  final notifier = RemindersNotifier(ref);
  ref.listen<PrayerState>(prayerProvider, (previous, next) {
    if (previous == null) return;
    final changed = previous.times != next.times ||
        previous.latitude != next.latitude ||
        previous.longitude != next.longitude ||
        previous.method != next.method;
    if (changed) notifier.onPrayerChanged(next);
  });
  return notifier;
});
