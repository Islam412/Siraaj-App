import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_models.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import '../ui/appearance_models.dart';
import '../ui/appearance_providers.dart';
import 'sync_client.dart';
import 'sync_client_provider.dart';

class SyncStatus {
  final bool enabled;
  final bool initialized;
  final bool syncing;
  final bool online;
  final String url;
  final String? error;
  final int pendingOps;
  final int revision;
  final DateTime? lastSyncedAt;

  const SyncStatus({
    this.enabled = false,
    this.initialized = false,
    this.syncing = false,
    this.online = false,
    this.url = '',
    this.error,
    this.pendingOps = 0,
    this.revision = 0,
    this.lastSyncedAt,
  });

  SyncStatus copyWith({
    bool? enabled,
    bool? initialized,
    bool? syncing,
    bool? online,
    String? url,
    String? error,
    bool clearError = false,
    int? pendingOps,
    int? revision,
    DateTime? lastSyncedAt,
  }) {
    return SyncStatus(
      enabled: enabled ?? this.enabled,
      initialized: initialized ?? this.initialized,
      syncing: syncing ?? this.syncing,
      online: online ?? this.online,
      url: url ?? this.url,
      error: clearError ? null : (error ?? this.error),
      pendingOps: pendingOps ?? this.pendingOps,
      revision: revision ?? this.revision,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

class SyncController extends StateNotifier<SyncStatus> {
  final Ref _ref;
  Timer? _timer;
  bool _started = false;
  bool _busy = false;

  SyncController(this._ref) : super(const SyncStatus());

  void start() {
    if (_started) return;
    _started = true;
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => syncNow());
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) syncNow();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<Map<String, String>> _normalizeContent(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((e) => e.map((k, v) => MapEntry('$k', '$v')))
        .toList();
  }

  Future<void> syncNow() async {
    if (_busy || !mounted) return;
    _busy = true;
    final client = _ref.read(syncClientProvider);
    try {
      final url = await client.syncUrl();
      if (url.isEmpty) {
        if (mounted) {
          state = state.copyWith(
            enabled: false,
            url: '',
            syncing: false,
            online: false,
            pendingOps: (await client.pendingOps()).length,
            clearError: true,
          );
        }
        return;
      }

      if (mounted) {
        state = state.copyWith(
          enabled: true,
          url: url,
          syncing: true,
          clearError: true,
        );
      }

      // 1) Check server and initialize it from this device if it is empty.
      final health = await client.health();
      var initialized = health['initialized'] == true;
      if (!initialized) {
        final auth = _ref.read(authProvider);
        if (!auth.initialized) {
          // Try again on the next tick after local auth is loaded.
          if (mounted) state = state.copyWith(syncing: false);
          return;
        }
        final content = _ref.read(contentProvider);
        final globalUi = _ref.read(globalUiConfigProvider);
        final currentUserId = auth.currentUser?.id;
        final localPrefs = _ref.read(userUiPrefsProvider);
        await client.bootstrap({
          'users': auth.users.map((u) => u.toJson()).toList(),
          'roles': auth.roles.map((r) => r.toJson()).toList(),
          'settings': auth.settings.toJson(),
          'announcements': content.announcements,
          'hadiths': content.hadiths,
          'azkar': content.azkar,
          for (final collection in ContentNotifier.libraryCollections)
            collection: content.itemsFor(collection),
          'uiConfig': globalUi.toJson(),
          if (currentUserId != null && currentUserId.isNotEmpty)
            'userPrefs': {currentUserId: localPrefs.toJson()},
        });
        initialized = true;
      }

      // 2) Flush queued local changes (needs a valid login token).
      var pending = await client.pendingOps();
      String? opError;
      if (pending.isNotEmpty) {
        final token = await client.token();
        if (token != null && token.isNotEmpty) {
          final result = await client.pushOps(pending);
          final remove = <int>{};
          final applied = result['applied'];
          if (applied is List) {
            for (final item in applied) {
              final index = int.tryParse('$item');
              if (index != null) remove.add(index);
            }
          }
          final rejected = result['rejected'];
          if (rejected is List) {
            for (final item in rejected) {
              if (item is Map) {
                final index = int.tryParse('${item['index']}');
                if (index != null) remove.add(index);
              }
            }
            if (rejected.isNotEmpty) {
              final first = rejected.first;
              if (first is Map) {
                opError = '${first['error'] ?? 'تم رفض بعض التعديلات'}';
              }
            }
          }
          if (remove.isNotEmpty) await client.removeOpsAt(remove);
          pending = await client.pendingOps();
        }
      }

      // 3) Pull latest state. Do not overwrite local content while there are
      // still unsent local mutations (offline queue).
      final remote = await client.fetchState();
      var revision = int.tryParse('${remote['revision'] ?? 0}') ?? 0;
      if (initialized && remote['initialized'] == true) {
        // Global UI config (icon overrides + global visibility) is shared by
        // the admin dashboard and must reach every device promptly, even on
        // devices that never logged in.
        if (remote['uiConfig'] is Map) {
          await _ref.read(globalUiConfigProvider.notifier).applyRemote(
                GlobalUiConfig.fromJson(
                  Map<String, dynamic>.from(remote['uiConfig'] as Map),
                ),
              );
        }
        // Per-account personalization follows the account across devices. It
        // is applied only when there are no unsent local mutations so an
        // offline change is never overwritten before it is pushed.
        if (pending.isEmpty &&
            remote['userPrefs'] is Map &&
            _ref.read(authProvider).currentUser != null) {
          await _ref.read(userUiPrefsProvider.notifier).applyRemote(
                UserUiPrefs.fromJson(
                  Map<String, dynamic>.from(remote['userPrefs'] as Map),
                ),
              );
        }
        final missingLibrary = ContentNotifier.libraryCollections
            .where((c) => remote[c] is! List)
            .toList();
        if (pending.isEmpty) {
          final contentNotifier = _ref.read(contentProvider.notifier);
          List<Map<String, String>>? optionalLibrary(String key) =>
              remote[key] is List
                  ? _normalizeContent(remote[key])
                  : null;
          await contentNotifier.applyRemoteContent(
            announcements: _normalizeContent(remote['announcements']),
            hadiths: _normalizeContent(remote['hadiths']),
            azkar: _normalizeContent(remote['azkar']),
            books: optionalLibrary('books'),
            lectures: optionalLibrary('lectures'),
            podcasts: optionalLibrary('podcasts'),
            radio: optionalLibrary('radio'),
            stories: optionalLibrary('stories'),
            videos: optionalLibrary('videos'),
            contactLinks: optionalLibrary('contactLinks'),
            hadithCategories: optionalLibrary('hadithCategories'),
            hadithLibrary: optionalLibrary('hadithLibrary'),
            azkarCategories: optionalLibrary('azkarCategories'),
            azkarLibrary: optionalLibrary('azkarLibrary'),
            duas: optionalLibrary('duas'),
            asmaAllah: optionalLibrary('asmaAllah'),
            muhasaba: optionalLibrary('muhasaba'),
            zakat: optionalLibrary('zakat'),
            cities: optionalLibrary('cities'),
            reciters: optionalLibrary('reciters'),
            qiraat: optionalLibrary('qiraat'),
            tafsirBooks: optionalLibrary('tafsirBooks'),
            khatamPlans: optionalLibrary('khatamPlans'),
          );

          // Older server state files may not contain the library collections
          // yet. An authenticated content manager seeds them so that every
          // device sees the same editable data (including deletions).
          if (missingLibrary.isNotEmpty &&
              _ref.read(authProvider).can(Permissions.manageContent)) {
            final token = await client.token();
            if (token != null && token.isNotEmpty) {
              final local = _ref.read(contentProvider);
              final seedOps = <SyncOp>[];
              for (final collection in missingLibrary) {
                final items = local.itemsFor(collection);
                if (items.isNotEmpty) {
                  seedOps.add(SyncOp(
                    collection: collection,
                    op: 'replace',
                    id: collection,
                    data: {'items': items},
                  ));
                }
              }
              if (seedOps.isNotEmpty) {
                final seedResult = await client.pushOps(seedOps);
                final nextRevision = int.tryParse(
                    '${seedResult['revision'] ?? revision}');
                if (nextRevision != null && nextRevision > revision) {
                  revision = nextRevision;
                }
              }
            }
          }

          final users = remote['users'];
          final roles = remote['roles'];
          if (users is List && roles is List) {
            final authNotifier = _ref.read(authProvider.notifier);
            await authNotifier.applySyncedState(
              users: users
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList(),
              roles: roles
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList(),
              settings: remote['settings'] is Map
                  ? Map<String, dynamic>.from(remote['settings'] as Map)
                  : null,
            );
          }
        }
        if (revision > 0) await client.saveRevision(revision);
      }

      if (mounted) {
        state = state.copyWith(
          enabled: true,
          initialized: initialized,
          syncing: false,
          online: true,
          url: url,
          error: opError,
          clearError: opError == null,
          pendingOps: pending.length,
          revision: revision,
          lastSyncedAt: DateTime.now(),
        );
      }
    } on SyncException catch (e) {
      if (mounted) {
        state = state.copyWith(
          enabled: true,
          syncing: false,
          online: false,
          url: (await client.syncUrl()),
          error: e.message,
          pendingOps: (await client.pendingOps()).length,
        );
      }
    } catch (e) {
      if (mounted) {
        state = state.copyWith(
          syncing: false,
          online: false,
          error: 'تعذرت المزامنة الآن',
          pendingOps: (await client.pendingOps()).length,
        );
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> setServerUrl(String url) async {
    final client = _ref.read(syncClientProvider);
    await client.setSyncUrl(url);
    await syncNow();
  }
}

final syncProvider =
    StateNotifierProvider<SyncController, SyncStatus>((ref) {
  return SyncController(ref);
});
