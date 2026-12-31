import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_l10n.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

/// Persists the selected UI language (`ar` or `en`) in SharedPreferences.
class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('ar')) {
    _ready = _restore();
  }

  late final Future<void> _ready;
  bool _explicitlyChanged = false;

  /// Completes once the persisted locale has been restored (useful in tests).
  Future<void> get ready => _ready;

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(kLocalePrefsKey);
      if (!_explicitlyChanged && (saved == 'ar' || saved == 'en')) {
        if (mounted) {
          state = Locale(saved!);
        }
      }
    } catch (_) {
      // First run / no storage available: keep the Arabic default.
    }
  }

  Future<void> setLocale(String languageCode) async {
    final normalized = languageCode == 'en' ? 'en' : 'ar';
    _explicitlyChanged = true;
    if (state.languageCode != normalized && mounted) {
      state = Locale(normalized);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kLocalePrefsKey, normalized);
    } catch (_) {
      // Persistence is best-effort; the in-memory selection still applies.
    }
  }

  Future<void> toggle() => setLocale(state.languageCode == 'en' ? 'ar' : 'en');
}
