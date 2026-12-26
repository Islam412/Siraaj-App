import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_providers.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  final userId = ref.watch(
    authProvider.select(
      (s) => s.initialized ? (s.currentUser?.id ?? 'guest') : 'guest',
    ),
  );
  final key = userId == 'guest' ? 'isDarkMode' : 'isDarkMode_$userId';
  return ThemeModeNotifier(key);
});

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

/// Theme mode stored under a per-user key so each user's light/dark choice is
/// independent from every other user on the same device.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this.storageKey) : super(ThemeMode.light) {
    _loadThemeMode();
  }

  final String storageKey;

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(storageKey) ?? false;
    if (!mounted) return;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (!mounted) return;
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(storageKey, mode == ThemeMode.dark);
  }

  void toggleTheme() {
    setThemeMode(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
  }
}

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('ar'));
}
