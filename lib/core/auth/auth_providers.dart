import 'package:flutter_riverpod/flutter_riverpod.dart';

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
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _service;

  AuthNotifier(this._service) : super(const AuthState()) {
    _init();
  }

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
    if (password.length < 6) {
      _fail('كلمة المرور يجب أن تكون 6 أحرف على الأقل');
    }
  }

  void _validateEmail(String email) {
    final value = email.trim();
    if (value.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      _fail('صيغة البريد الإلكتروني غير صحيحة');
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
    if (found == null || !_service.verifyPassword(found, password)) {
      _fail('اسم المستخدم أو كلمة المرور غير صحيحة');
    }
    if (!found!.active) {
      _fail('هذا الحساب موقوف من قِبل الإدارة');
    }
    await _service.saveSession(found.id);
    state = state.copyWith(currentUser: found);
    return found;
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
    if (target!.active && target.roleId == 'admin' && state.activeAdmins <= 1) {
      _fail('يجب الإبقاء على مشرف عام نشط واحد على الأقل');
    }
    final users = state.users.where((u) => u.id != userId).toList();
    await _service.saveUsers(users);
    if (state.currentUser?.id == userId) {
      await logout();
    } else {
      state = state.copyWith(users: users);
    }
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
  }

  Future<void> deleteRole(String roleId) async {
    if (!can(Permissions.manageRoles)) {
      _fail('ليست لديك صلاحية إدارة الأدوار');
    }
    final role = _findRole(roleId);
    if (role == null) _fail('الدور غير موجود');
    if (role!.builtIn) _fail('لا يمكن حذف الأدوار الأساسية');
    final roles = state.roles.where((r) => r.id != roleId).toList();
    final users = state.users
        .map((u) => u.roleId == roleId ? u.copyWith(roleId: 'user') : u)
        .toList();
    await _service.saveRoles(roles);
    await _service.saveUsers(users);
    state = state.copyWith(roles: roles, users: users);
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
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});
