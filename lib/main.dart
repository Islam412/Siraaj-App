import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/notifications/notification_service.dart';
import 'core/providers/settings_provider.dart';
import 'core/router/app_router.dart';
import 'core/sync/sync_providers.dart';
import 'core/theme/app_palette.dart';
import 'core/theme/app_text.dart';
import 'core/theme/app_theme.dart';
import 'core/ui/appearance_models.dart';
import 'core/ui/appearance_providers.dart';
import 'features/reminders/providers/reminders_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: SiraajApp(),
    ),
  );
}

class SiraajApp extends ConsumerStatefulWidget {
  const SiraajApp({super.key});

  @override
  ConsumerState<SiraajApp> createState() => _SiraajAppState();
}

class _SiraajAppState extends ConsumerState<SiraajApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapServices());
  }

  void _bootstrapServices() {
    if (!mounted) return;
    // Reminders provider loads saved settings, asks for permission when needed
    // and schedules native notifications (or starts the in-app engine on web).
    ref.read(remindersProvider);
    unawaited(NotificationService.instance.init());
    // Optional sync: starts the periodic sync loop. If no server URL is set,
    // sync remains a harmless no-op and the app works fully offline.
    ref.read(syncProvider.notifier).start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(ref.read(syncProvider.notifier).syncNow());
      unawaited(ref.read(remindersProvider.notifier).refreshSchedule());
    }
  }

  @override
  void didChangePlatformBrightness() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final userPrefs = ref.watch(userUiPrefsProvider);
    final globalUi = ref.watch(globalUiConfigProvider);
    final effective = EffectiveAppearance.resolve(userPrefs, globalUi);

    final platformDark = WidgetsBinding
            .instance.platformDispatcher.platformBrightness ==
        Brightness.dark;
    final isDark = effective.themeMode == 'dark' ||
        (effective.themeMode == 'system' && platformDark);

    final palette = SiraajPalette.resolve(
      isDark: isDark,
      primarySeed: kColorPaletteOptions[effective.paletteIndex].primary,
      accentSeed: kAccentOptions[effective.accentIndex].color,
      primaryOverride: effective.primaryOverride,
      accentOverride: effective.accentOverride,
      backgroundOverride: effective.backgroundOverride,
      surfaceOverride: effective.surfaceOverride,
      fieldOverride: effective.fieldOverride,
      textOverride: effective.textOverride,
    );
    AppColors.apply(palette);
    AppColors.setBackgroundGradient(effective.gradientBackground);
    AppText.fontFamily = effective.fontFamily;
    final theme = AppTheme.build(
      palette: palette,
      radius: effective.radius,
      reducedMotion: effective.reducedMotion,
      headingFontFamily: effective.headingFontFamily,
      inputStyle: effective.inputStyle,
      gradientBackground: effective.gradientBackground,
    );

    return MaterialApp.router(
      title: 'Siraaj',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: appMessengerKey,
      theme: theme,
      darkTheme: theme,
      themeMode: ThemeMode.light,
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final media = MediaQuery.of(context);
        Widget content = child ?? const SizedBox.shrink();
        if (effective.gradientBackground) {
          content = DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.backgroundGradient),
            child: content,
          );
        }
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(effective.fontScale),
          ),
          child: content,
        );
      },
      routerConfig: AppRouter.router,
    );
  }
}
