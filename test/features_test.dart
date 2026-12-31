import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart'
    show
        Builder,
        Color,
        Column,
        Directionality,
        ElevatedButton,
        MaterialApp,
        Scaffold,
        Text,
        TextDirection,
        ThemeMode,
        ValueKey;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:siraaj/core/l10n/app_l10n.dart';
import 'package:siraaj/core/providers/settings_provider.dart';
import 'package:siraaj/core/sync/sync_client.dart';
import 'package:siraaj/core/ui/app_icon_image.dart';
import 'package:siraaj/core/ui/appearance_models.dart';
import 'package:siraaj/core/ui/appearance_providers.dart';
import 'package:siraaj/features/assistant/services/assistant_command_service.dart';
import 'package:siraaj/features/best_deeds/data/best_deeds_data.dart';
import 'package:siraaj/features/reminders/models/reminder_models.dart';
import 'package:siraaj/features/sunnah/data/sunnah_data.dart';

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
      expect(
        adhanIds,
        containsAll([
          'adhan',
          'adhan_short',
          'adhan_calm',
          'adhan_clear',
          'adhan_fajr',
          'adhan_warm',
          'adhan_echo',
          'adhan_soft',
        ]),
      );
      expect(adhanIds.length, 8);
      final salawatIds = ReminderSound.salawatSounds.map((s) => s.id).toList();
      expect(
        salawatIds,
        containsAll([
          'salawat_voice',
          'salawat_soft',
          'salawat_warm',
          'salawat_echo',
          'salawat_slow',
        ]),
      );
      expect(salawatIds.length, 5);
      expect(ReminderSound.adhanIds.toSet().intersection(salawatIds.toSet()),
          isEmpty);
      expect(ReminderSound.byId('adhan_short').androidRaw, 'adhan_short');
      expect(CounterSound.all.map((s) => s.id), contains('tick_wood'));
      expect(CounterSound.byId('tick_bell').asset,
          'assets/audio/tones/tick_bell.wav');
      expect(CounterSound.byId('unknown').id, CounterSound.all.first.id);
      expect(CounterSound.byId('none').asset, isEmpty);

      // Every reminder sound (including all adhan & salawat variants) is
      // bundled offline for Flutter assets, Android raw resources and iOS.
      // The Android keep.xml must protect all raw sounds from release
      // resource shrinking (they are referenced by name at runtime).
      final keepXml = File('android/app/src/main/res/raw/keep.xml');
      expect(keepXml.existsSync(), isTrue);
      final keepContent = keepXml.readAsStringSync();
      final bundled = ReminderSound.all.where((s) => s.asset.isNotEmpty);
      for (final sound in bundled) {
        expect(File(sound.asset).existsSync(), isTrue,
            reason: 'Missing asset ${sound.asset}');
        final raw = sound.androidRaw;
        if (raw != null && raw.isNotEmpty) {
          final ext = sound.asset.split('.').last;
          expect(
            File('android/app/src/main/res/raw/$raw.$ext').existsSync(),
            isTrue,
            reason: 'Missing Android raw $raw.$ext',
          );
          expect(keepContent, contains('@raw/$raw'));
          final iosName = sound.asset.split('/').last;
          expect(
            File('ios/Runner/$iosName').existsSync(),
            isTrue,
            reason: 'Missing iOS bundle sound $iosName',
          );
        }
      }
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

    test('custom colors, heading font, field style and background serialize', () {
      final prefs = UserUiPrefs.fromJson({
        'primaryColor': '#112233',
        'accentColor': 0xFFB8922A,
        'backgroundColor': '#0A0B0C',
        'surfaceColor': '#123456',
        'fieldColor': '#223344',
        'textColor': '#F0E8D8',
        'headingFontFamily': 'DroidKufi',
        'inputStyle': 'outlined',
        'backgroundStyle': 'gradient',
      });
      expect(prefs.primaryColorValue, 0xFF112233);
      expect(prefs.accentColorValue, 0xFFB8922A);
      expect(prefs.backgroundColorValue, 0xFF0A0B0C);
      expect(prefs.surfaceColorValue, 0xFF123456);
      expect(prefs.fieldColorValue, 0xFF223344);
      expect(prefs.textColorValue, 0xFFF0E8D8);
      expect(prefs.safeHeadingFontFamily, 'DroidKufi');
      expect(prefs.safeInputStyle, 'outlined');
      expect(prefs.safeBackgroundStyle, 'gradient');
      final encoded = prefs.toJson();
      final decoded = UserUiPrefs.fromJson(encoded);
      expect(decoded.primaryColorValue, prefs.primaryColorValue);
      expect(decoded.headingFontFamily, 'DroidKufi');
      expect(decoded.inputStyle, 'outlined');
      expect(decoded.backgroundStyle, 'gradient');

      const global = GlobalUiConfig(
        primaryColor: 0xFF123456,
        accentColor: 0xFFABCDEF,
        backgroundColor: 0xFF050505,
        surfaceColor: 0xFF151515,
        fieldColor: 0xFF202020,
        textColor: 0xFFEEEEEE,
        headingFontFamily: 'NotoNaskhArabic',
        inputStyle: 'underline',
        backgroundStyle: 'gradient',
        forceAppearance: true,
      );
      expect(global.hasAppearanceOverride, isTrue);
      final effective = EffectiveAppearance.resolve(prefs, global);
      expect(effective.primaryOverride, const Color(0xFF123456));
      expect(effective.accentOverride, const Color(0xFFABCDEF));
      expect(effective.backgroundOverride, const Color(0xFF050505));
      expect(effective.surfaceOverride, const Color(0xFF151515));
      expect(effective.fieldOverride, const Color(0xFF202020));
      expect(effective.textOverride, const Color(0xFFEEEEEE));
      expect(effective.headingFontFamily, 'NotoNaskhArabic');
      expect(effective.inputStyle, 'underline');
      expect(effective.gradientBackground, isTrue);
      expect(effective.primaryColor, const Color(0xFF123456));

      // Invalid custom values are ignored and fall back to palette defaults.
      final safe = UserUiPrefs.fromJson({
        'primaryColor': 'not-a-color',
        'headingFontFamily': 'ComicSans',
        'inputStyle': 'weird',
        'backgroundStyle': 'noise',
      });
      expect(safe.primaryColorValue, isNull);
      expect(safe.headingFontFamily, isNull);
      expect(safe.safeInputStyle, 'filled');
      expect(safe.safeBackgroundStyle, 'solid');
    });

    test('per-account appearance changes are queued to sync outbox', () async {
      final client = SyncClient(
        httpClient: MockClient((_) async => http.Response('{}', 200)),
      );
      final notifier = UserUiNotifier(
        'siraaj_ui_prefs_sync_test',
        userId: 'usr_1',
        sync: client,
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await notifier.setPrimaryColor(0xFF102030);
      await notifier.setInputStyle('underline');
      final pending = await client.pendingOps();
      expect(pending, isNotEmpty);
      final op = pending.last;
      expect(op.collection, 'userPrefs');
      expect(op.id, 'usr_1');
      expect(op.op, 'upsert');
      expect(op.data?['primaryColor'], 0xFF102030);
      expect(op.data?['inputStyle'], 'underline');
      expect(op.data?['followGlobalAppearance'], isFalse);

      // Remote prefs are applied without creating another outbox entry.
      final before = (await client.pendingOps()).length;
      await notifier.applyRemote(
        const UserUiPrefs(
          themeMode: 'dark',
          paletteIndex: 2,
          inputStyle: 'outlined',
        ),
      );
      expect(notifier.state.themeMode, 'dark');
      expect((await client.pendingOps()).length, before);
      notifier.dispose();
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

    test('section icons support user fixed picks and admin uploads', () async {
      // All feature icons used by the catalog exist offline.
      for (final feature in kAppFeatures) {
        expect(File(feature.iconAsset).existsSync(), isTrue,
            reason: 'Missing icon ${feature.iconAsset}');
      }
      for (final option in kAppIconOptions) {
        expect(File(option.asset).existsSync(), isTrue,
            reason: 'Missing picker icon ${option.asset}');
      }
      expect(featureByRoute('/best-deeds'), isNotNull);
      expect(featureByRoute('/sunnah'), isNotNull);

      final user = UserUiPrefs.fromJson({
        'iconOverrides': {
          '/quran': 'assets/icons/best_deeds.png',
          '/hadith': 'assets/icons/not-in-fixed-set.png',
          '/radio': 'data:image/png;base64,aGVsbG8=',
        },
      });
      expect(user.iconOverrides, {'/quran': 'assets/icons/best_deeds.png'});

      const global = GlobalUiConfig(
        iconOverrides: {'/quran': 'assets/icons/sunnah.png'},
      );
      expect(
        user.iconFor('/quran', global, 'assets/icons/quran.png'),
        'assets/icons/best_deeds.png',
      );
      expect(
        user.iconFor('/hadith', global, 'assets/icons/hadith.png'),
        'assets/icons/hadith.png',
      );

      final pngData = 'data:image/png;base64,aGVsbG8=';
      final parsedGlobal = GlobalUiConfig.fromJson({
        'iconOverrides': {
          '/best-deeds': pngData,
          '/sunnah': 'data:image/png;base64,@@not-base64@@',
          '/radio': 'javascript:alert(1)',
        },
      });
      expect(parsedGlobal.iconOverrides['/best-deeds'], pngData);
      expect(parsedGlobal.iconOverrides.containsKey('/sunnah'), isFalse);
      expect(parsedGlobal.iconOverrides.containsKey('/radio'), isFalse);

      // Uploaded bytes become a size-checked data URI.
      final upload = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 1, 2, 3,
      ]);
      final dataUri = iconDataUriFromBytes(upload);
      expect(dataUri, startsWith('data:image/png;base64,'));
      expect(decodeCustomIconBytes(dataUri!), upload);
      expect(iconDataUriFromBytes(Uint8List.fromList([1, 2, 3])), isNull);

      // Personal icon choices persist per account and sync in userPrefs.
      final client = SyncClient(
        httpClient: MockClient((_) async => http.Response('{}', 200)),
      );
      final notifier = UserUiNotifier(
        'siraaj_ui_prefs_icon_test',
        userId: 'usr_icon',
        sync: client,
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await notifier.setUserIcon('/quran', 'assets/icons/best_deeds.png');
      await notifier.setUserIcon('/sunnah', 'assets/icons/sunnah.png');
      expect(notifier.state.iconOverrides['/quran'],
          'assets/icons/best_deeds.png');
      final pending = await client.pendingOps();
      expect(pending.last.data?['iconOverrides'], {
        '/quran': 'assets/icons/best_deeds.png',
        '/sunnah': 'assets/icons/sunnah.png',
      });
      await notifier.setUserIcon('/quran', null);
      expect(notifier.state.iconOverrides.containsKey('/quran'), isFalse);
      notifier.dispose();
    });

    test('best deeds and sunnah content is complete and offline', () {
      final ids = kBestDeedsOccasions.map((o) => o.id).toSet();
      expect(
        ids,
        containsAll([
          'general',
          'ramadan',
          'dhul_hijjah',
          'arafah',
          'last_ten',
        ]),
      );
      for (final occasion in kBestDeedsOccasions) {
        expect(occasion.items.length, greaterThanOrEqualTo(5));
        for (final item in occasion.items) {
          expect(item.title.trim(), isNotEmpty);
          expect(item.detail.trim(), isNotEmpty);
          expect(item.evidence.trim(), isNotEmpty);
        }
      }
      expect(currentBestDeedsOccasionId(month: 9, day: 10), 'ramadan');
      expect(currentBestDeedsOccasionId(month: 9, day: 21), 'last_ten');
      expect(currentBestDeedsOccasionId(month: 12, day: 1), 'dhul_hijjah');
      expect(currentBestDeedsOccasionId(month: 12, day: 9), 'arafah');
      expect(currentBestDeedsOccasionId(month: 3, day: 5), 'general');

      expect(kSunnahCategories.length, greaterThanOrEqualTo(6));
      expect(totalSunnahItems(), greaterThanOrEqualTo(30));
      final itemIds = <String>{};
      for (final category in kSunnahCategories) {
        expect(category.items, isNotEmpty);
        for (final item in category.items) {
          expect(itemIds.add(item.id), isTrue,
              reason: 'Duplicate sunnah id ${item.id}');
          expect(item.title.trim(), isNotEmpty);
          expect(item.detail.trim(), isNotEmpty);
          expect(item.evidence.trim(), isNotEmpty);
        }
      }
    });
  });

  group('language toggle', () {
    test('locale defaults to Arabic, toggles and persists', () async {
      final notifier = LocaleNotifier();
      await notifier.ready;
      expect(notifier.state.languageCode, 'ar');

      await notifier.toggle();
      expect(notifier.state.languageCode, 'en');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(kLocalePrefsKey), 'en');
      notifier.dispose();

      final restored = LocaleNotifier();
      await restored.ready;
      expect(restored.state.languageCode, 'en');
      await restored.setLocale('ar');
      expect(restored.state.languageCode, 'ar');
      restored.dispose();
    });

    test('feature catalog and screen titles are bilingual', () {
      final quran = featureByRoute('/quran')!;
      expect(quran.titleForLocale(false), 'القرآن الكريم');
      expect(quran.titleForLocale(true), 'Holy Qur’an');
      expect(featureByRoute('/best-deeds')!.titleForLocale(true), 'Best Deeds');
      expect(featureByRoute('/sunnah')!.titleForLocale(true), 'Live the Sunnah');

      expect(localizedScreenTitle('تخصيص الواجهة', false), 'تخصيص الواجهة');
      expect(localizedScreenTitle('تخصيص الواجهة', true), 'Appearance Studio');
      expect(localizedScreenTitle('أوقات الصلاة', true), 'Prayer Times');
      expect(themeModeLabel('dark', isEn: true), 'Dark');
      expect(iconFrameLabel('glow', isEn: true), 'Glow');
    });

    testWidgets('toggle switches text and direction between Arabic and English',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              final locale = ref.watch(localeProvider);
              return MaterialApp(
                locale: locale,
                supportedLocales: kAppSupportedLocales,
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: Builder(
                  builder: (context) => Scaffold(
                    body: Column(
                      children: [
                        Text(context.l10n.t('مرحبا', 'Hello')),
                        ElevatedButton(
                          key: const ValueKey('toggle_language_test'),
                          onPressed: () =>
                              ref.read(localeProvider.notifier).toggle(),
                          child: const Text('toggle'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('مرحبا'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('مرحبا'))),
        TextDirection.rtl,
      );

      await tester.tap(find.byKey(const ValueKey('toggle_language_test')));
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('Hello'))),
        TextDirection.ltr,
      );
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
