import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/prayer/services/prayer_time_service.dart';
import '../../features/reminders/models/reminder_models.dart';
import '../providers/prayer_providers.dart';

/// Global messenger key so in-app reminders can be shown from background
/// timers on platforms without native scheduled notifications (web/desktop).
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Wraps flutter_local_notifications and schedules Adhan + recurring dhikr
/// reminders. On Android/iOS/macOS reminders are scheduled natively so they
/// keep working while the app is closed. On web/desktop the app shows in-app
/// reminders while it is open (custom reminders + Adhan).
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initFuture;
  bool _ready = false;
  bool _exactAllowed = false;
  String? _lastError;

  bool get supportsNativeScheduling =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  bool get isReady => _ready;
  String? get lastError => _lastError;

  Future<void> init() {
    // Share one initialization future so concurrent callers (app startup +
    // reminders schedule) all await the same completed setup.
    return _initFuture ??= _doInit();
  }

  Future<void> _doInit() async {
    if (!supportsNativeScheduling) return;
    try {
      tz_data.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        // Fall back to UTC if the platform timezone cannot be resolved.
      }

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_siraaj'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          defaultPresentAlert: true,
          defaultPresentSound: true,
          defaultPresentBadge: true,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          defaultPresentAlert: true,
          defaultPresentSound: true,
          defaultPresentBadge: true,
        ),
      );
      await _plugin.initialize(settings: settings);
      await _refreshExactAlarmCapability();
      _ready = true;
    } catch (e) {
      _lastError = '$e';
      debugPrint('NotificationService init failed: $e');
    }
  }

  Future<void> _refreshExactAlarmCapability() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _exactAllowed = true;
      return;
    }
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      _exactAllowed = await android?.canScheduleExactNotifications() ?? false;
    } catch (_) {
      _exactAllowed = false;
    }
  }

  AndroidScheduleMode get _scheduleMode => _exactAllowed
      ? AndroidScheduleMode.exactAllowWhileIdle
      : AndroidScheduleMode.inexactAllowWhileIdle;

  /// Requests notification permission (and exact alarm access on Android when
  /// [exactAlarms] is true). Returns whether notifications are permitted.
  Future<bool> requestPermissions({bool exactAlarms = false}) async {
    if (!supportsNativeScheduling) return true;
    await init();
    if (!_ready) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted =
            await android?.requestNotificationsPermission() ?? true;
        if (exactAlarms) {
          try {
            if (!(await android?.canScheduleExactNotifications() ?? false)) {
              await android?.requestExactAlarmsPermission();
            }
          } catch (_) {
            // Exact alarms are optional; inexact scheduling still works.
          }
        }
        await _refreshExactAlarmCapability();
        return granted;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        return await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        final macos = _plugin.resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>();
        return await macos?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return true;
    } catch (e) {
      _lastError = '$e';
      return false;
    }
  }

  String _channelId(ReminderSound sound) => 'siraaj_${sound.id}_v1';

  Future<void> _ensureAndroidChannel(ReminderSound sound) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;
    try {
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          _channelId(sound),
          'سراج · ${sound.label}',
          description: 'تنبيهات الأذان والأذكار المتكررة بصوت ${sound.label}',
          importance: Importance.max,
          playSound: true,
          sound: sound.androidRaw == null
              ? null
              : RawResourceAndroidNotificationSound(sound.androidRaw!),
          enableVibration: true,
          audioAttributesUsage: AudioAttributesUsage.notification,
        ),
      );
    } catch (e) {
      debugPrint('createNotificationChannel failed: $e');
    }
  }

  NotificationDetails _detailsFor(ReminderSound sound) {
    final iosSound = sound.asset.split('/').last;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId(sound),
        'سراج · ${sound.label}',
        channelDescription: 'تنبيهات الأذان والأذكار المتكررة بصوت ${sound.label}',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: sound.androidRaw == null
            ? null
            : RawResourceAndroidNotificationSound(sound.androidRaw!),
        enableVibration: true,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: iosSound,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: iosSound,
      ),
    );
  }

  final AudioPlayer _inAppPlayer = AudioPlayer();
  bool _inAppPlayerConfigured = false;

  /// Plays a bundled reminder sound in-app (web/desktop engine and fallback).
  Future<void> playInAppSound(String soundId) async {
    final sound = ReminderSound.byId(soundId);
    if (sound.asset.isEmpty) return;
    try {
      if (!_inAppPlayerConfigured) {
        _inAppPlayerConfigured = true;
        await _inAppPlayer.setReleaseMode(ReleaseMode.stop);
      }
      await _inAppPlayer.stop();
      await _inAppPlayer.play(
        AssetSource(sound.asset.replaceFirst('assets/', '')),
      );
    } catch (e) {
      debugPrint('playInAppSound failed: $e');
    }
  }

  bool _isSalawatReminder(CustomReminder reminder) {
    if (ReminderSound.isSalawatSound(reminder.soundId)) return true;
    if (reminder.id == ReminderSound.salawatPresetId) return true;
    return reminder.text.contains('صل') || reminder.text.contains('صلى');
  }

  /// Cancels previously scheduled reminder notifications and schedules the
  /// current Adhan + custom reminder configuration.
  Future<void> reschedule({
    required RemindersState settings,
    required PrayerState prayer,
  }) async {
    if (!settings.initialized) return;
    if (!supportsNativeScheduling) return;
    await init();
    if (!_ready) return;
    try {
      // Remove any previous reminder schedule; notifications already shown
      // stay in the tray.
      try {
        await _plugin.cancelAllPendingNotifications();
      } catch (_) {
        await _plugin.cancelAll();
      }

      final now = DateTime.now();
      final pending = <_PendingReminder>[];
      final usedSounds = <String>{};

      if (settings.adhanEnabled &&
          prayer.hasLocation &&
          settings.enabledPrayers.isNotEmpty) {
        final adhanSound = ReminderSound.byId(settings.adhanSoundId);
        usedSounds.add(adhanSound.id);
        final today = DateTime(now.year, now.month, now.day);
        const prayerKeys = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

        // Schedule the next 7 days so times follow the daily drift accurately.
        for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
          final date = today.add(Duration(days: dayOffset));
          final Map<String, DateTime> times;
          try {
            times = PrayerTimeService.getPrayerTimesMap(
              PrayerTimeService.getPrayerTimes(
                latitude: prayer.latitude!,
                longitude: prayer.longitude!,
                date: date,
                method: prayer.method,
              ),
            );
          } catch (_) {
            continue;
          }
          for (var i = 0; i < prayerKeys.length; i++) {
            final key = prayerKeys[i];
            if (!settings.enabledPrayers.contains(key)) continue;
            final time = times[key];
            if (time == null || !time.isAfter(now)) continue;
            final nameAr = kPrayerArabicNames[key] ?? key;
            pending.add(
              _PendingReminder(
                id: 1000 + dayOffset * 10 + i,
                when: time,
                title: 'حان وقت صلاة $nameAr',
                body: 'حيّ على الصلاة، حيّ على الفلاح — تقبّل الله منك.',
                sound: adhanSound,
                payload: 'adhan:$key',
              ),
            );
          }
        }
      }

      // Schedule upcoming repetitions of each custom reminder (including the
      // Salawat reminder) explicitly so each fires with its selected sound.
      final horizon = now.add(const Duration(days: 7));
      for (var idx = 0; idx < settings.customReminders.length; idx++) {
        final reminder = settings.customReminders[idx];
        if (!reminder.enabled || reminder.text.trim().isEmpty) continue;
        final sound = ReminderSound.byId(reminder.soundId);
        usedSounds.add(sound.id);
        final minutes = reminder.intervalMinutes.clamp(1, 1440);
        final salawat = _isSalawatReminder(reminder);
        final baseId = 20000 + idx * 300;
        var when = now.add(Duration(minutes: minutes));
        var count = 0;
        while (when.isBefore(horizon) && count < 300) {
          pending.add(
            _PendingReminder(
              id: baseId + count,
              when: when,
              title: salawat ? 'الصلاة على النبي ﷺ' : 'تذكير بذكر',
              body: reminder.text,
              sound: sound,
              payload: 'custom:${reminder.id}',
            ),
          );
          when = when.add(Duration(minutes: minutes));
          count++;
        }
      }

      pending.sort((a, b) => a.when.compareTo(b.when));
      final isApple = defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS;
      // iOS/macOS keep at most 64 pending notifications; Android allows more.
      final limit = isApple ? 60 : 400;
      final toSchedule =
          pending.length > limit ? pending.sublist(0, limit) : pending;

      for (final soundId in usedSounds) {
        await _ensureAndroidChannel(ReminderSound.byId(soundId));
      }

      for (final item in toSchedule) {
        final tzTime = tz.TZDateTime(
          tz.local,
          item.when.year,
          item.when.month,
          item.when.day,
          item.when.hour,
          item.when.minute,
          0,
        );
        if (!tzTime.isAfter(tz.TZDateTime.now(tz.local))) continue;
        await _plugin.zonedSchedule(
          id: item.id,
          title: item.title,
          body: item.body,
          scheduledDate: tzTime,
          notificationDetails: _detailsFor(item.sound),
          androidScheduleMode: _scheduleMode,
          payload: item.payload,
        );
      }

      debugPrint('Reminders scheduled: ${toSchedule.length} notifications '
          '(${usedSounds.length} sounds).');
    } catch (e) {
      _lastError = '$e';
      debugPrint('reschedule reminders failed: $e');
    }
  }

  /// Shows an immediate test notification (or an in-app banner on platforms
  /// without native notification support).
  Future<bool> showTest({
    required String title,
    required String body,
    String soundId = 'chime_golden',
  }) async {
    final sound = ReminderSound.byId(soundId);
    if (!supportsNativeScheduling) {
      showInApp(title: title, body: body);
      return false;
    }
    await init();
    if (!_ready) {
      showInApp(title: title, body: body);
      return false;
    }
    try {
      await _ensureAndroidChannel(sound);
      await _plugin.show(
        id: 9001,
        title: title,
        body: body,
        notificationDetails: _detailsFor(sound),
        payload: 'test',
      );
      return true;
    } catch (e) {
      _lastError = '$e';
      showInApp(title: title, body: body);
      return false;
    }
  }

  /// In-app fallback used on web/desktop (and when notifications are
  /// unavailable) so reminders still work while the app is open.
  void showInApp({required String title, required String body}) {
    final messenger = appMessengerKey.currentState;
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 8),
        behavior: SnackBarBehavior.floating,
        content: Text(
          '$title\n$body',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        action: SnackBarAction(
          label: 'حسناً',
          onPressed: () => messenger.hideCurrentSnackBar(),
        ),
      ),
    );
  }

  /// Stable notification id in the 2000..9999 range derived from reminder id.
  static int customNotificationId(String reminderId) {
    var hash = 2166136261;
    for (final unit in reminderId.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return 2000 + (hash % 8000);
  }
}

class _PendingReminder {
  final int id;
  final DateTime when;
  final String title;
  final String body;
  final ReminderSound sound;
  final String payload;

  const _PendingReminder({
    required this.id,
    required this.when,
    required this.title,
    required this.body,
    required this.sound,
    required this.payload,
  });
}
