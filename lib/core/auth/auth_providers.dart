import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/content_providers.dart';
import '../sync/sync_client.dart';
import '../sync/sync_client_provider.dart';
import 'auth_models.dart';
import 'auth_service.dart';

class AuthState {
  final bool initialized;
  final AppUser? currentUser;
  final List<AppUser> users;
  final List<AppRole> roles;
  final AppSettings settings;

  const AuthState({
    this.initialized = false,
    this.currentUser,
    this.users = const [],
    this.roles = const [],
    this.settings = const AppSettings(),
  });

  AuthState copyWith({
    bool? initialized,
    AppUser? currentUser,
    bool clearUser = false,
    List<AppUser>? users,
    List<AppRole>? roles,
    AppSettings? settings,
  }) {
    return AuthState(
      initialized: initialized ?? this.initialized,
      currentUser: clearUser ? null : (currentUser ?? this.currentUser),
      users: users ?? this.users,
      roles: roles ?? this.roles,
      settings: settings ?? this.settings,
    );
  }

  AppRole roleFor(String roleId) {
    for (final role in roles) {
      if (role.id == roleId) return role;
    }
    return AppRole.regularRole();
  }

  AppRole? get currentRole =>
      currentUser == null ? null : roleFor(currentUser!.roleId);

  int get activeAdmins => users
      .where((u) => u.active && u.roleId == 'admin')
      .length;

  int get activeUsers => users.where((u) => u.active).length;

  bool get isAdmin => currentUser?.roleId == 'admin';

  String get currentRoleName => currentRole?.name ?? 'مستخدم عادي';

  bool can(String permission) {
    final user = currentUser;
    if (user == null || !user.active) return false;
    final role = roleFor(user.roleId);
    if (role.id == 'admin') return true;
    return role.permissions.contains(permission);
  }

  /// Dashboard access is granted to admins, roles with `dashboard.view`, or
  /// custom roles created by an admin that have any management permission.
  bool get canAccessDashboard {
    final user = currentUser;
    if (user == null || !user.active) return false;
    if (isAdmin) return true;
    if (can(Permissions.dashboardView)) return true;
    return Permissions.manageKeys.any(can);
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _service;
  final Ref? _ref;

  AuthNotifier(this._service, [this._ref]) : super(const AuthState()) {
    _init();
  }

  SyncClient? get _sync => _ref?.read(syncClientProvider);

  Future<void> _init() async {
    final snap = await _service.load();
    if (!mounted) return;
    state = AuthState(
      initialized: true,
      currentUser: snap.currentUser,
      users: snap.users,
      roles: snap.roles,
      settings: snap.settings,
    );
  }

  bool can(String permission) => state.can(permission);

  bool get isAdmin => state.isAdmin;

  AppUser? _findUser(String userId) {
    for (final user in state.users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  AppRole? _findRole(String roleId) {
    for (final role in state.roles) {
      if (role.id == roleId) return role;
    }
    return null;
  }

  String get currentRoleName => state.currentRoleName;

  String _normalizeUsername(String value) => value.trim().toLowerCase();

  bool _usernameTaken(String username, {String? ignoreId}) {
    final target = _normalizeUsername(username);
    return state.users.any(
      (u) => u.id != ignoreId && _normalizeUsername(u.username) == target,
    );
  }

  bool _emailTaken(String email, {String? ignoreId}) {
    final target = email.trim().toLowerCase();
    if (target.isEmpty) return false;
    return state.users.any(
      (u) => u.id != ignoreId && u.email.trim().toLowerCase() == target,
    );
  }

  Never _fail(String message) => throw AuthException(message);

  void _validateUsername(String username) {
    final value = username.trim();
    final pattern = RegExp(r'^[\u0600-\u06FFA-Za-z0-9_.\-]{2,30}$');
    if (!pattern.hasMatch(value)) {
      _fail('اسم المستخدم يجب أن يكون 2-30 حرفاً (عربي/إنجليزي/أرقام و . _ -)');
    }
  }

  void _validatePassword(String password) {
    if (password.length < 4) {
      _fail('كلمة المرور يجب أن تكون 4 أحرف على الأقل');
    }
  }

  void _validateEmail(String email) {
    final value = email.trim();
    if (value.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      _fail('صيغة البريد الإلكتروني غير صحيحة');
    }
  }

  Future<void> _enqueue(
    String collection,
    String op,
    String id,
    Map<String, dynamic>? data,
  ) async {
    await _sync?.enqueue(
      collection: collection,
      op: op,
      id: id,
      data: data,
    );
  }

  /// Applies a full state snapshot received from the sync server.
  Future<void> applySyncedState({
    required List<Map<String, dynamic>> users,
    required List<Map<String, dynamic>> roles,
    Map<String, dynamic>? settings,
  }) async {
    if (users.isEmpty) return;
    // The sync server hides password hashes from regular accounts. Preserve
    // any hash we already know locally for the same account id so offline
    // login keeps working on this device.
    final localById = <String, AppUser>{
      for (final user in state.users) user.id: user,
    };
    final parsedUsers = users.map((json) {
      var parsed = AppUser.fromJson(json);
      final local = localById[parsed.id];
      if (parsed.passwordHash.isEmpty &&
          local != null &&
          local.passwordHash.isNotEmpty) {
        parsed = parsed.copyWith(
          salt: local.salt,
          passwordHash: local.passwordHash,
        );
      }
      return parsed;
    }).toList();
    var parsedRoles = roles.map(AppRole.fromJson).toList();
    if (!parsedRoles.any((r) => r.id == 'admin')) {
      parsedRoles.add(AppRole.adminRole());
    }
    if (!parsedRoles.any((r) => r.id == 'user')) {
      parsedRoles.add(AppRole.regularRole());
    }
    // Built-in admin always keeps full permissions, including new ones.
    parsedRoles = parsedRoles
        .map((r) => r.id == 'admin' ? AppRole.adminRole() : r)
        .toList();
    final currentId = state.currentUser?.id;
    AppUser? nextCurrent;
    if (currentId != null) {
      for (final user in parsedUsers) {
        if (user.id == currentId && user.active) {
          nextCurrent = user;
          break;
        }
      }
    }
    final nextSettings = settings != null
        ? AppSettings.fromJson(settings)
        : state.settings;

    await _service.saveUsers(parsedUsers);
    await _service.saveRoles(parsedRoles);
    await _service.saveSettings(nextSettings);
    if (currentId != null && nextCurrent == null) {
      await _service.saveSession(null);
    }
    if (!mounted) return;
    state = state.copyWith(
      initialized: true,
      users: parsedUsers,
      roles: parsedRoles,
      settings: nextSettings,
      currentUser: nextCurrent,
      clearUser: nextCurrent == null,
    );
  }

  Future<void> _applyServerAuthResult(
    SyncLoginResult result, {
    AppUser? userOverride,
  }) async {
    final remoteState = result.state;
    final rawUsers = remoteState['users'];
    final rawRoles = remoteState['roles'];
    final settings = remoteState['settings'];
    if (rawUsers is List && rawRoles is List) {
      await applySyncedState(
        users: rawUsers
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList(),
        roles: rawRoles
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList(),
        settings:
            settings is Map ? Map<String, dynamic>.from(settings) : null,
      );
    }
    final rawContent = remoteState;
    if (_ref != null && rawContent['announcements'] is List) {
      List<Map<String, String>> norm(dynamic value) {
        if (value is! List) return const [];
        return value
            .whereType<Map>()
            .map((e) => e.map((k, v) => MapEntry('$k', '$v')))
            .toList();
      }

      List<Map<String, String>>? optional(dynamic value) =>
          value is List ? norm(value) : null;
      await _ref!.read(contentProvider.notifier).applyRemoteContent(
            announcements: norm(rawContent['announcements']),
            hadiths: norm(rawContent['hadiths']),
            azkar: norm(rawContent['azkar']),
            books: optional(rawContent['books']),
            lectures: optional(rawContent['lectures']),
            podcasts: optional(rawContent['podcasts']),
            radio: optional(rawContent['radio']),
            stories: optional(rawContent['stories']),
            videos: optional(rawContent['videos']),
            contactLinks: optional(rawContent['contactLinks']),
          );
    }
    if (userOverride != null) {
      // Make sure the freshly authenticated account exists in the local users
      // list (fresh device login with a server-only account).
      final users = [...state.users];
      final index = users.indexWhere((u) => u.id == userOverride.id);
      if (index >= 0) {
        users[index] = userOverride;
      } else {
        users.add(userOverride);
      }
      await _service.saveUsers(users);
      await _service.saveSession(userOverride.id);
      if (mounted) {
        state = state.copyWith(
          initialized: true,
          users: users,
          currentUser: userOverride,
          clearUser: false,
        );
      }
    }
  }

  Future<void> _tryServerLogin(
    String identifier,
    String password, {
    String? expectedUserId,
  }) async {
    final client = _sync;
    if (client == null) return;
    for (var attempt = 0; attempt < 4; attempt++) {
      try {
        final url = await client.syncUrl();
        if (url.isEmpty) return;
        if (expectedUserId != null &&
            state.currentUser?.id != expectedUserId) {
          return;
        }
        await client.login(identifier: identifier, password: password);
        // The user may have logged out or switched account while the server
        // request was in flight; never keep a token for the wrong session.
        if (expectedUserId != null &&
            state.currentUser?.id != expectedUserId) {
          await client.clearToken();
        }
        return;
      } on SyncException catch (e) {
        final transient = e.network || e.statusCode == 409 || e.statusCode == 503;
        if (!transient || attempt == 3) return;
        // On a fresh sync server the bootstrap may not have finished yet
        // (409). Retry in the background so dashboard edits still reach every
        // device. Offline logins continue working locally meanwhile.
        await Future<void>.delayed(Duration(seconds: attempt == 0 ? 2 : 3));
      } catch (_) {
        return;
      }
    }
  }

  Future<AppUser?> login(String identifier, String password) async {
    final key = identifier.trim().toLowerCase();
    if (key.isEmpty || password.isEmpty) {
      _fail('أدخل اسم المستخدم وكلمة المرور');
    }
    AppUser? found;
    for (final user in state.users) {
      if (_normalizeUsername(user.username) == key ||
          (user.email.isNotEmpty && user.email.trim().toLowerCase() == key)) {
        found = user;
        break;
      }
    }
    if (found != null && _service.verifyPassword(found, password)) {
      if (!found.active) {
        _fail('هذا الحساب موقوف من قِبل الإدارة');
      }
      await _service.saveSession(found.id);
      state = state.copyWith(currentUser: found);
      // Fetch a sync token in the background so the local login is instant
      // even when the sync server is unreachable.
      unawaited(
        _tryServerLogin(identifier, password, expectedUserId: found.id),
      );
      return found;
    }

    // Local login failed: if a sync server is configured, try it. This lets a
    // fresh device sign in with users created on another device.
    final client = _sync;
    if (client != null) {
      try {
        final url = await client.syncUrl();
        if (url.isNotEmpty) {
          final result = await client.login(
            identifier: identifier,
            password: password,
          );
          final remoteUser = AppUser.fromJson(result.user);
          await _applyServerAuthResult(result, userOverride: remoteUser);
          return remoteUser;
        }
      } on SyncException catch (e) {
        if (e.statusCode != null) _fail(e.message);
      } catch (_) {
        // Fall through to the local error message.
      }
    }
    _fail('اسم المستخدم أو كلمة المرور غير صحيحة');
  }

  Future<AppUser> signup({
    required String username,
    required String password,
    required String displayName,
    required String email,
  }) async {
    if (!state.settings.allowSignup) {
      _fail('التسجيل متوقف حالياً من قِبل الإدارة');
    }
    _validateUsername(username);
    _validatePassword(password);
    _validateEmail(email);
    if (_usernameTaken(username)) _fail('اسم المستخدم مستخدم بالفعل');
    if (_emailTaken(email)) _fail('البريد الإلكتروني مستخدم بالفعل');

    final client = _sync;
    if (client != null) {
      final url = await client.syncUrl();
      if (url.isNotEmpty) {
        try {
          final result = await client.signup(
            username: username.trim(),
            password: password,
            displayName: displayName.trim().isEmpty
                ? username.trim()
                : displayName.trim(),
            email: email.trim(),
          );
          final user = AppUser.fromJson(result.user);
          await _applyServerAuthResult(result, userOverride: user);
          return user;
        } on SyncException catch (e) {
          if (e.network) {
            _fail('إنشاء الحساب يحتاج اتصالاً بخادم المزامنة');
          }
          _fail(e.message);
        }
      }
    }

    final user = _service.buildUser(
      username: username,
      password: password,
      displayName: displayName,
      email: email,
      roleId: 'user',
    );
    final users = [...state.users, user];
    await _service.saveUsers(users);
    await _service.saveSession(user.id);
    state = state.copyWith(users: users, currentUser: user);
    return user;
  }

  Future<void> logout() async {
    await _service.saveSession(null);
    await _sync?.clearToken();
    state = state.copyWith(clearUser: true);
  }

  // -------------------------------------------------------------------------
  // Admin operations
  // -------------------------------------------------------------------------

  Future<AppUser> createUser({
    required String username,
    required String password,
    required String displayName,
    required String email,
    required String roleId,
  }) async {
    if (!can(Permissions.manageUsers)) {
      _fail('ليست لديك صلاحية إدارة المستخدمين');
    }
    _validateUsername(username);
    _validatePassword(password);
    _validateEmail(email);
    if (_usernameTaken(username)) _fail('اسم المستخدم مستخدم بالفعل');
    if (_emailTaken(email)) _fail('البريد الإلكتروني مستخدم بالفعل');
    if (!state.roles.any((r) => r.id == roleId)) {
      _fail('الدور المحدد غير موجود');
    }
    final user = _service.buildUser(
      username: username,
      password: password,
      displayName: displayName,
      email: email,
      roleId: roleId,
    );
    final users = [...state.users, user];
    await _service.saveUsers(users);
    state = state.copyWith(users: users);
    await _enqueue('users', 'upsert', user.id, user.toJson());
    return user;
  }

  Future<void> updateUser(
    String userId, {
    String? displayName,
    String? email,
    String? roleId,
    bool? active,
    String? newPassword,
  }) async {
    if (!can(Permissions.manageUsers)) {
      _fail('ليست لديك صلاحية إدارة المستخدمين');
    }
    final index = state.users.indexWhere((u) => u.id == userId);
    if (index < 0) _fail('المستخدم غير موجود');
    var target = state.users[index];

    if (email != null) {
      _validateEmail(email);
      if (_emailTaken(email, ignoreId: userId)) {
        _fail('البريد الإلكتروني مستخدم بالفعل');
      }
    }
    if (roleId != null && !state.roles.any((r) => r.id == roleId)) {
      _fail('الدور المحدد غير موجود');
    }

    final nextRole = roleId ?? target.roleId;
    final nextActive = active ?? target.active;
    final isSelf = state.currentUser?.id == userId;
    if (isSelf && !nextActive) {
      _fail('لا يمكنك إيقاف حسابك الحالي');
    }
    final wasActiveAdmin = target.active && target.roleId == 'admin';
    final becomesActiveAdmin = nextActive && nextRole == 'admin';
    if (wasActiveAdmin && !becomesActiveAdmin && state.activeAdmins <= 1) {
      _fail('يجب الإبقاء على مشرف عام نشط واحد على الأقل');
    }

    if (displayName != null) target = target.copyWith(displayName: displayName.trim());
    if (email != null) target = target.copyWith(email: email.trim());
    if (roleId != null) target = target.copyWith(roleId: roleId);
    if (active != null) target = target.copyWith(active: active);
    if (newPassword != null && newPassword.isNotEmpty) {
      _validatePassword(newPassword);
      target = _service.resetPassword(target, newPassword);
    }

    final users = [...state.users];
    users[index] = target;
    await _service.saveUsers(users);

    if (isSelf) {
      state = state.copyWith(users: users, currentUser: target);
    } else {
      state = state.copyWith(users: users);
    }
    await _enqueue('users', 'upsert', target.id, target.toJson());
  }

  Future<void> deleteUser(String userId) async {
    if (!can(Permissions.manageUsers)) {
      _fail('ليست لديك صلاحية إدارة المستخدمين');
    }
    final target = _findUser(userId);
    if (target == null) _fail('المستخدم غير موجود');
    if (state.currentUser?.id == userId) {
      _fail('لا يمكنك حذف حسابك الحالي');
    }
    if (target.active && target.roleId == 'admin' && state.activeAdmins <= 1) {
      _fail('يجب الإبقاء على مشرف عام نشط واحد على الأقل');
    }
    final users = state.users.where((u) => u.id != userId).toList();
    await _service.saveUsers(users);
    if (state.currentUser?.id == userId) {
      await logout();
    } else {
      state = state.copyWith(users: users);
    }
    await _enqueue('users', 'delete', userId, null);
  }

  Future<void> saveRole(AppRole role) async {
    if (!can(Permissions.manageRoles)) {
      _fail('ليست لديك صلاحية إدارة الأدوار');
    }
    if (role.id == 'admin') {
      _fail('صلاحيات المشرف العام ثابتة ولا يمكن تعديلها');
    }
    final name = role.name.trim();
    if (name.length < 2) _fail('اسم الدور مطلوب');
    final cleanPermissions = role.permissions
        .where((p) => Permissions.allKeys.contains(p))
        .toSet()
        .toList();
    final normalized = role.copyWith(
      name: name,
      description: role.description.trim(),
      permissions: cleanPermissions,
    );
    final roles = [...state.roles];
    final index = roles.indexWhere((r) => r.id == role.id);
    if (index >= 0) {
      roles[index] = normalized;
    } else {
      roles.add(normalized);
    }
    await _service.saveRoles(roles);
    state = state.copyWith(roles: roles);
    await _enqueue('roles', 'upsert', normalized.id, normalized.toJson());
  }

  Future<void> deleteRole(String roleId) async {
    if (!can(Permissions.manageRoles)) {
      _fail('ليست لديك صلاحية إدارة الأدوار');
    }
    final role = _findRole(roleId);
    if (role == null) _fail('الدور غير موجود');
    if (role.builtIn) _fail('لا يمكن حذف الأدوار الأساسية');
    final roles = state.roles.where((r) => r.id != roleId).toList();
    final affectedIds = state.users
        .where((u) => u.roleId == roleId)
        .map((u) => u.id)
        .toSet();
    final users = state.users
        .map((u) => u.roleId == roleId ? u.copyWith(roleId: 'user') : u)
        .toList();
    await _service.saveRoles(roles);
    await _service.saveUsers(users);
    state = state.copyWith(roles: roles, users: users);
    await _enqueue('roles', 'delete', roleId, null);
    for (final user in users) {
      if (affectedIds.contains(user.id)) {
        await _enqueue('users', 'upsert', user.id, user.toJson());
      }
    }
  }

  AppRole createEmptyRole() => AppRole(
        id: _service.newId('role'),
        name: '',
        description: '',
        permissions: const [Permissions.dashboardView],
      );

  Future<void> updateSettings(AppSettings settings) async {
    if (!can(Permissions.manageSettings)) {
      _fail('ليست لديك صلاحية تعديل الإعدادات');
    }
    await _service.saveSettings(settings);
    state = state.copyWith(settings: settings);
    await _enqueue('settings', 'upsert', 'app', settings.toJson());
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider), ref);
});
