import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siraaj/core/sync/sync_client.dart';
import 'package:siraaj/core/ui/appearance_models.dart';
import 'package:siraaj/core/ui/appearance_providers.dart';
import 'package:siraaj/features/assistant/services/assistant_command_service.dart';
import 'package:siraaj/features/reminders/models/reminder_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('reminder models', () {
    test('round-trips custom reminders and clamps invalid input', () {
      const reminder = CustomReminder(
        id: 'r1',
        text: 'سبحان الله وبحمده',
        intervalMinutes: 30,
        soundId: 'chime_golden',
        enabled: true,
        createdAt: '2026-01-01T00:00:00.000Z',
      );
      final decoded = decodeCustomReminders(jsonEncode([reminder.toJson()]));
      expect(decoded.length, 1);
      expect(decoded.first.text, reminder.text);
      expect(decoded.first.intervalMinutes, 30);
      expect(decoded.first.enabled, isTrue);

      final bad = decodeCustomReminders(jsonEncode([
        {
          'id': 'r2',
          'text': 'أستغفر الله',
          'intervalMinutes': 99999,
          'soundId': 'missing',
          'enabled': false,
        }
      ]));
      expect(bad.first.intervalMinutes, 1440);
      expect(bad.first.enabled, isFalse);
      expect(decodeCustomReminders('not-json'), isEmpty);
    });

    test('sounds resolve with a safe fallback and Arabic intervals format', () {
      expect(ReminderSound.byId('adhan').androidRaw, 'adhan');
      expect(ReminderSound.byId('salawat_voice').androidRaw,
          'salawat_muhammad');
      expect(ReminderSound.byId('unknown').id, ReminderSound.all.first.id);

      expect(formatIntervalArabic(1), 'كل 1 دقيقة');
      expect(formatIntervalArabic(60), 'كل ساعة');
      expect(formatIntervalArabic(120), 'كل ساعتين');
      expect(formatIntervalArabic(90), 'كل 1 ساعة و30 دقيقة');

      // Selectable adhan variants and counter/repetition sounds.
      final adhanIds = ReminderSound.adhanSounds.map((s) => s.id).toList();
      expect(adhanIds, containsAll(['adhan', 'adhan_short', 'adhan_calm', 'adhan_clear']));
      expect(ReminderSound.byId('adhan_short').androidRaw, 'adhan_short');
      expect(CounterSound.all.map((s) => s.id), contains('tick_wood'));
      expect(CounterSound.byId('tick_bell').asset,
          'assets/audio/tones/tick_bell.wav');
      expect(CounterSound.byId('unknown').id, CounterSound.all.first.id);
      expect(CounterSound.byId('none').asset, isEmpty);
    });
  });

  group('assistant command parser', () {
    test('navigates to sections in Arabic and English', () {
      final reminders =
          AssistantCommandService.parse('افتح التذكيرات');
      expect(reminders?.type, AssistantActionType.navigate);
      expect(reminders?.route, '/reminders');

      final appearance = AssistantCommandService.parse('open sync');
      expect(appearance?.type, AssistantActionType.navigate);
      expect(appearance?.route, '/sync');

      final quran = AssistantCommandService.parse('اذهب إلى قارئ القرآن');
      expect(quran?.route, '/quran-reader');
    });

    test('controls theme and Adhan toggles', () {
      final dark = AssistantCommandService.parse('فعل الوضع الليلي');
      expect(dark?.type, AssistantActionType.setTheme);
      expect(dark?.themeMode, 'dark');

      final light = AssistantCommandService.parse('أوقف الوضع الليلي');
      expect(light?.type, AssistantActionType.setTheme);
      expect(light?.themeMode, 'light');

      final toggle = AssistantCommandService.parse('بدل الثيم');
      expect(toggle?.type, AssistantActionType.setTheme);
      expect(toggle?.themeMode, 'toggle');

      final adhanOn = AssistantCommandService.parse('شغل الأذان');
      expect(adhanOn?.type, AssistantActionType.adhanOn);

      final adhanOff = AssistantCommandService.parse('أوقف تنبيهات الصلاة');
      expect(adhanOff?.type, AssistantActionType.adhanOff);
    });

    test('adds salawat and custom dhikr reminders', () {
      final salawat =
          AssistantCommandService.parse('ذكرني بالصلاة على النبي كل ساعة');
      expect(salawat?.type, AssistantActionType.addReminder);
      expect(salawat?.soundId, 'salawat_voice');
      expect(salawat?.intervalMinutes, 60);
      expect(salawat?.reminderText, contains('اللهم صل'));

      final dhikr =
          AssistantCommandService.parse('ذكرني كل ساعتين بسبحان الله');
      expect(dhikr?.type, AssistantActionType.addReminder);
      expect(dhikr?.intervalMinutes, 120);
      expect(dhikr?.soundId, 'chime_golden');
      expect(dhikr?.reminderText, contains('سبحان الله'));

      final question = AssistantCommandService.parse('ما حكم الصلاة؟');
      expect(question, isNull);
    });
  });

  group('appearance personalization', () {
    test('global UI config filters hidden routes and applies icons', () {
      final config = GlobalUiConfig.fromJson({
        'hiddenRoutes': ['/quran', '/quran', 'bad', '/radio'],
        'iconOverrides': {
          '/quran': 'assets/icons/books.png',
          'bad': 'x',
          '/hadith': '',
        },
      });
      expect(config.hiddenRoutes, ['/quran', '/radio']);
      expect(config.isVisible('/quran'), isFalse);
      expect(config.isVisible('/hadith'), isTrue);
      expect(config.iconFor('/quran', 'assets/icons/quran.png'),
          'assets/icons/books.png');
      expect(config.iconFor('/hadith', 'assets/icons/hadith.png'),
          'assets/icons/hadith.png');

      const prefs = UserUiPrefs(
        hiddenRoutes: ['/quran'],
        featureOrder: ['/radio', '/quran', '/hadith'],
      );
      final features = prefs.orderedFeatures(config);
      final routes = features.map((f) => f.route).toList();
      expect(routes, isNot(contains('/quran')));
      expect(routes, isNot(contains('/radio')));
      expect(routes.first, '/hadith');
      expect(routes.toSet().length, routes.length);
    });

    test('each user has independent persisted preferences', () async {
      final userA = UserUiNotifier('siraaj_ui_prefs_test_a');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await userA.setHidden('/quran', true);
      await userA.setAccentIndex(2);
      await userA.setFontScale(1.25);
      await userA.moveFeature('/radio', -1);
      expect(userA.state.isHidden('/quran'), isTrue);
      expect(userA.state.accentIndex, 2);
      expect(userA.state.fontScale, 1.25);

      final userB = UserUiNotifier('siraaj_ui_prefs_test_b');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(userB.state.isHidden('/quran'), isFalse);
      expect(userB.state.accentIndex, 0);
      expect(userB.state.fontScale, 1.0);
      expect(userB.state.featureOrder, isEmpty);

      final reloadA = UserUiNotifier('siraaj_ui_prefs_test_a');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(reloadA.state.isHidden('/quran'), isTrue);
      expect(reloadA.state.accentIndex, 2);
      expect(reloadA.state.fontScale, 1.25);

      await userA.reset();
      final resetA = UserUiNotifier('siraaj_ui_prefs_test_a');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(resetA.state.isHidden('/quran'), isFalse);
      expect(resetA.state.accentIndex, 0);

      userA.dispose();
      userB.dispose();
      reloadA.dispose();
      resetA.dispose();
    });

    test('admin global appearance overrides user when followed or forced', () {
      final config = GlobalUiConfig.fromJson({
        'themeMode': 'dark',
        'paletteIndex': 3,
        'accentIndex': 5,
        'fontFamily': 'NotoSansArabic',
        'fontScale': 1.2,
        'cornerStyle': 'sharp',
        'reducedMotion': true,
        'iconFrameIndex': 2,
        'forceAppearance': true,
      });
      expect(config.hasAppearanceOverride, isTrue);
      expect(config.forceAppearance, isTrue);
      expect(config.paletteIndex, 3);
      expect(config.fontFamily, 'NotoSansArabic');

      // Invalid values from older/broken servers are dropped.
      final invalid = GlobalUiConfig.fromJson({
        'themeMode': 'neon',
        'paletteIndex': 99,
        'fontFamily': 'ComicSans',
        'cornerStyle': 'blob',
        'fontScale': 9,
      });
      expect(invalid.themeMode, isNull);
      expect(invalid.paletteIndex, isNull);
      expect(invalid.fontFamily, isNull);
      expect(invalid.cornerStyle, isNull);
      expect(invalid.fontScale, 1.5);

      const user = UserUiPrefs(
        paletteIndex: 1,
        accentIndex: 2,
        fontFamily: 'Amiri',
        fontScale: 1.0,
        cornerStyle: 'pill',
        themeMode: 'light',
      );
      const forced = GlobalUiConfig(
        paletteIndex: 4,
        accentIndex: 1,
        fontFamily: 'DroidKufi',
        fontScale: 1.3,
        cornerStyle: 'sharp',
        themeMode: 'system',
        forceAppearance: true,
      );
      final effective = EffectiveAppearance.resolve(user, forced);
      expect(effective.paletteIndex, 4);
      expect(effective.fontFamily, 'DroidKufi');
      expect(effective.fontScale, 1.3);
      expect(effective.cornerStyle, 'sharp');
      expect(effective.themeModeValue, ThemeMode.system);
      expect(effective.fromGlobal, isTrue);

      // Without admin override, the user's own preferences apply.
      final own = EffectiveAppearance.resolve(user, const GlobalUiConfig());
      expect(own.paletteIndex, 1);
      expect(own.fontFamily, 'Amiri');
      expect(own.fromGlobal, isFalse);
    });
  });

  group('sync client', () {
    test('normalizes URL, clears session on URL change and coalesces ops',
        () async {
      final client = SyncClient(
        httpClient: MockClient((_) async => http.Response('{}', 200)),
      );
      await client.setSyncUrl('http://192.168.1.20:8080///');
      expect(await client.syncUrl(), 'http://192.168.1.20:8080');

      await client.saveToken('tok');
      await client.saveRevision(7);
      await client.setSyncUrl('http://192.168.1.21:8080');
      expect(await client.token(), isNull);
      expect(await client.lastRevision(), 0);

      await client.enqueue(
        collection: 'announcements',
        op: 'upsert',
        id: 'a1',
        data: {'id': 'a1', 'title': 'old'},
      );
      await client.enqueue(
        collection: 'announcements',
        op: 'upsert',
        id: 'a1',
        data: {'id': 'a1', 'title': 'new'},
      );
      await client.enqueue(
        collection: 'hadiths',
        op: 'upsert',
        id: 'h1',
        data: {'id': 'h1'},
      );
      final pending = await client.pendingOps();
      expect(pending.length, 2);
      expect(pending.first.data?['title'], 'new');
      await client.removeOpsAt({0});
      expect((await client.pendingOps()).single.id, 'h1');
    });

    test('login stores token and returns state; unauthorized state clears token',
        () async {
      final client = SyncClient(
        httpClient: MockClient((request) async {
          if (request.url.path == '/api/login') {
            return http.Response(
              jsonEncode({
                'token': 'abc123',
                'user': {'id': 'u1', 'username': 'admin'},
                'state': {
                  'revision': 5,
                  'users': [
                    {'id': 'u1', 'username': 'admin'}
                  ],
                  'roles': [],
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          if (request.url.path == '/api/state') {
            return http.Response(
              jsonEncode({'error': 'unauthorized', 'message': 'انتهت الجلسة'}),
              401,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response('{}', 404);
        }),
      );
      await client.setSyncUrl('http://sync.test');
      final result = await client.login(identifier: 'admin', password: 'x');
      expect(result.token, 'abc123');
      expect(await client.token(), 'abc123');
      expect(result.state['revision'], 5);

      await expectLater(
        () => client.fetchState(),
        throwsA(isA<SyncException>().having((e) => e.statusCode, 'status', 401)),
      );
      expect(await client.token(), isNull);
    });
  });
}
