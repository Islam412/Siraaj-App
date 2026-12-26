import 'dart:async';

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

      final usedSounds = <String>{};

      if (settings.adhanEnabled &&
          prayer.hasLocation &&
          settings.enabledPrayers.isNotEmpty) {
        final adhanSound = ReminderSound.byId(settings.adhanSoundId);
        usedSounds.add(adhanSound.id);
        await _ensureAndroidChannel(adhanSound);
        final details = _detailsFor(adhanSound);
        final now = DateTime.now();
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
            final tzTime = tz.TZDateTime(
              tz.local,
              time.year,
              time.month,
              time.day,
              time.hour,
              time.minute,
              0,
            );
            if (!tzTime.isAfter(tz.TZDateTime.now(tz.local))) continue;
            final nameAr = kPrayerArabicNames[key] ?? key;
            await _plugin.zonedSchedule(
              id: 1000 + dayOffset * 10 + i,
              title: 'حان وقت صلاة $nameAr',
              body: 'حيّ على الصلاة، حيّ على الفلاح — تقبّل الله منك.',
              scheduledDate: tzTime,
              notificationDetails: details,
              androidScheduleMode: _scheduleMode,
              payload: 'adhan:$key',
            );
          }
        }
      }

      for (final reminder in settings.customReminders) {
        if (!reminder.enabled || reminder.text.trim().isEmpty) continue;
        final sound = ReminderSound.byId(reminder.soundId);
        usedSounds.add(sound.id);
        await _ensureAndroidChannel(sound);
        final minutes = reminder.intervalMinutes.clamp(1, 1440);
        await _plugin.periodicallyShowWithDuration(
          id: customNotificationId(reminder.id),
          title: reminder.text.contains('صل') ||
                  reminder.text.contains('صلى')
              ? 'تذكير بالصلاة على النبي ﷺ'
              : 'تذكير بذكر',
          body: reminder.text,
          repeatDurationInterval: Duration(minutes: minutes),
          notificationDetails: _detailsFor(sound),
          androidScheduleMode: _scheduleMode,
          payload: 'custom:${reminder.id}',
        );
      }

      debugPrint('Reminders scheduled (${usedSounds.length} sounds).');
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
