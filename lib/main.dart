import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/notifications/notification_service.dart';
import 'core/providers/settings_provider.dart';
import 'core/router/app_router.dart';
import 'core/sync/sync_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/ui/appearance_providers.dart';
import 'features/reminders/providers/reminders_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts are bundled locally (Amiri); never fetch fonts from the internet.
  GoogleFonts.config.allowRuntimeFetching = false;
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
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final fontScale = ref.watch(userUiPrefsProvider.select((p) => p.fontScale));
    final accent = ref.watch(userUiPrefsProvider.select((p) => p.accentColor));

    return MaterialApp.router(
      title: 'Siraaj',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: appMessengerKey,
      theme: _withAccent(AppTheme.lightTheme, accent),
      darkTheme: _withAccent(AppTheme.darkTheme, accent),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(fontScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: AppRouter.router,
    );
  }

  ThemeData _withAccent(ThemeData base, Color accent) {
    final isDark = base.brightness == Brightness.dark;
    final primary = isDark && accent.computeLuminance() < 0.3
        ? HSLColor.fromColor(accent).withLightness(0.62).toColor()
        : accent;
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        secondary: primary,
        tertiary: primary,
        onSecondary: Colors.white,
      ),
      iconTheme: base.iconTheme.copyWith(color: primary),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.amiri(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.amiri(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
