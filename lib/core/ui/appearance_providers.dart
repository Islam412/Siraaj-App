import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_models.dart';
import '../auth/auth_providers.dart';
import '../sync/sync_client_provider.dart';
import 'appearance_models.dart';

/// Global UI configuration (shared section icons + global visibility).
/// Edits require `manage_ui` and are queued to the sync server so every
/// connected device receives them automatically.
class GlobalUiNotifier extends StateNotifier<GlobalUiConfig> {
  GlobalUiNotifier(this._ref) : super(const GlobalUiConfig()) {
    _load();
  }

  final Ref _ref;

  static const String prefsKey = 'siraaj_global_ui_v1';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final next = GlobalUiConfig.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
      if (mounted) state = next;
    } catch (_) {
      // Keep defaults on corrupted data.
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, jsonEncode(state.toJson()));
  }

  void _ensurePermission() {
    if (!_ref.read(authProvider).can(Permissions.manageUi)) {
      throw const AuthException('ليست لديك صلاحية تعديل الواجهة والأيقونات');
    }
  }

  Future<void> applyRemote(GlobalUiConfig config) async {
    final current = jsonEncode(state.toJson());
    final next = jsonEncode(config.toJson());
    if (current == next) return;
    if (mounted) state = config;
    await _persist();
  }

  Future<void> _commit(GlobalUiConfig next) async {
    if (mounted) state = next;
    await _persist();
    await _ref.read(syncClientProvider).enqueue(
          collection: 'uiConfig',
          op: 'upsert',
          id: 'app',
          data: state.toJson(),
        );
  }

  Future<void> setVisibility(String route, bool visible) async {
    _ensurePermission();
    if (featureByRoute(route) == null) return;
    final hidden = List<String>.from(state.hiddenRoutes);
    if (visible) {
      hidden.remove(route);
    } else if (!hidden.contains(route)) {
      hidden.add(route);
    }
    await _commit(state.copyWith(hiddenRoutes: hidden));
  }

  /// Pass null/empty to restore the feature's default icon.
  Future<void> setIcon(String route, String? asset) async {
    _ensurePermission();
    if (featureByRoute(route) == null) return;
    final icons = Map<String, String>.from(state.iconOverrides);
    final cleaned = (asset ?? '').trim();
    if (cleaned.isEmpty) {
      icons.remove(route);
    } else {
      icons[route] = cleaned;
    }
    await _commit(state.copyWith(iconOverrides: icons));
  }

  Future<void> reset() async {
    _ensurePermission();
    await _commit(const GlobalUiConfig());
  }
}

final globalUiConfigProvider =
    StateNotifierProvider<GlobalUiNotifier, GlobalUiConfig>(
  (ref) => GlobalUiNotifier(ref),
);

/// Per-user UI personalization. The storage key includes the current account
/// id (or `guest`), so every user's preferences are completely independent.
class UserUiNotifier extends StateNotifier<UserUiPrefs> {
  UserUiNotifier(this.storageKey) : super(const UserUiPrefs()) {
    _load();
  }

  final String storageKey;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final next = UserUiPrefs.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
      if (mounted) state = next;
    } catch (_) {
      // Ignore corrupted prefs.
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(state.toJson()));
  }

  Future<void> _commit(UserUiPrefs next) async {
    if (!mounted) return;
    state = next;
    await _persist();
  }

  Future<void> setHidden(String route, bool hidden) async {
    if (featureByRoute(route) == null) return;
    final list = List<String>.from(state.hiddenRoutes);
    if (hidden) {
      if (!list.contains(route)) list.add(route);
    } else {
      list.remove(route);
    }
    await _commit(state.copyWith(hiddenRoutes: list));
  }

  Future<void> moveFeature(String route, int delta) async {
    final order = state.effectiveOrder();
    final index = order.indexOf(route);
    if (index < 0) return;
    final target = index + delta;
    if (target < 0 || target >= order.length) return;
    final moved = order.removeAt(index);
    order.insert(target, moved);
    await _commit(state.copyWith(featureOrder: order));
  }

  Future<void> setAccentIndex(int index) async {
    final safe = index.clamp(0, kAccentOptions.length - 1);
    await _commit(state.copyWith(accentIndex: safe));
  }

  Future<void> setFontScale(double scale) async {
    await _commit(state.copyWith(fontScale: scale.clamp(0.85, 1.4)));
  }

  Future<void> setIconFrame(String frame) async {
    final safe = kIconFrameOptions.contains(frame) ? frame : 'none';
    await _commit(state.copyWith(iconFrame: safe));
  }

  Future<void> reset() async {
    await _commit(const UserUiPrefs());
  }
}

final userUiPrefsProvider =
    StateNotifierProvider<UserUiNotifier, UserUiPrefs>((ref) {
  final userId = ref.watch(
    authProvider.select(
      (s) => s.initialized ? (s.currentUser?.id ?? 'guest') : 'guest',
    ),
  );
  return UserUiNotifier('siraaj_ui_prefs_v1_$userId');
});
