import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_models.dart';

class AuthSnapshot {
  final List<AppUser> users;
  final List<AppRole> roles;
  final AppSettings settings;
  final AppUser? currentUser;

  const AuthSnapshot({
    required this.users,
    required this.roles,
    required this.settings,
    required this.currentUser,
  });
}

/// Local-first authentication storage backed by SharedPreferences.
/// Passwords are salted and hashed with SHA-256; no plain password is saved.
class AuthService {
  static const String _usersKey = 'siraaj_auth_users_v1';
  static const String _rolesKey = 'siraaj_auth_roles_v1';
  static const String _settingsKey = 'siraaj_auth_settings_v1';
  static const String _sessionKey = 'siraaj_auth_session_v1';

  static const String defaultAdminUsername = 'admin';
  static const String defaultAdminPassword = 'admin123';
  static const String defaultAdminEmail = 'admin@siraaj.app';

  // Owner-requested super admin account: username `super`, email
  // `islam@gmail.com`, password `super`. Only the salted hash is stored here
  // (never a plaintext password); the account can change its password later.
  static const String superAdminUsername = 'super';
  static const String superAdminEmail = 'islam@gmail.com';
  static const String _superSalt = 'siraaj_super_seed_salt_v1';
  static const String _superHash =
      'f4d70d117e88832ba747f539e0fdfd510ff1e14ae41aaec2a9776898d46178cb';

  String newId(String prefix) {
    final now = DateTime.now().microsecondsSinceEpoch;
    final rnd = Random().nextInt(99999);
    return '${prefix}_${now}_$rnd';
  }

  String newSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String hashPassword(String password, String salt) {
    return sha256.convert(utf8.encode('$salt::$password')).toString();
  }

  bool verifyPassword(AppUser user, String password) {
    if (user.salt.isEmpty || user.passwordHash.isEmpty) return false;
    return hashPassword(password, user.salt) == user.passwordHash;
  }

  AppUser buildUser({
    required String username,
    required String password,
    required String displayName,
    required String email,
    required String roleId,
    bool active = true,
  }) {
    final salt = newSalt();
    return AppUser(
      id: newId('usr'),
      username: username.trim(),
      displayName: displayName.trim().isEmpty ? username.trim() : displayName.trim(),
      email: email.trim(),
      roleId: roleId,
      salt: salt,
      passwordHash: hashPassword(password, salt),
      active: active,
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  AppUser resetPassword(AppUser user, String newPassword) {
    final salt = newSalt();
    return user.copyWith(
      salt: salt,
      passwordHash: hashPassword(newPassword, salt),
    );
  }

  Future<AuthSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();

    List<AppRole> roles = [];
    final rawRoles = prefs.getString(_rolesKey);
    if (rawRoles != null && rawRoles.isNotEmpty) {
      try {
        roles = (jsonDecode(rawRoles) as List)
            .whereType<Map>()
            .map((e) => AppRole.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {
        roles = [];
      }
    }
    if (!roles.any((r) => r.id == 'admin')) roles.add(AppRole.adminRole());
    if (!roles.any((r) => r.id == 'user')) roles.add(AppRole.regularRole());
    // Built-in admin always keeps full permissions.
    roles = roles.map((r) => r.id == 'admin' ? AppRole.adminRole() : r).toList();
    await _saveRoles(prefs, roles);

    List<AppUser> users = [];
    final rawUsers = prefs.getString(_usersKey);
    if (rawUsers != null && rawUsers.isNotEmpty) {
      try {
        users = (jsonDecode(rawUsers) as List)
            .whereType<Map>()
            .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {
        users = [];
      }
    }
    if (users.isEmpty) {
      users.add(buildUser(
        username: defaultAdminUsername,
        password: defaultAdminPassword,
        displayName: 'مدير التطبيق',
        email: defaultAdminEmail,
        roleId: 'admin',
      ));
    }
    // Always make sure the owner's super admin account exists (without
    // overwriting a password the owner may have changed later).
    final hasSuper = users.any(
      (u) =>
          u.username.trim().toLowerCase() == superAdminUsername ||
          u.email.trim().toLowerCase() == superAdminEmail,
    );
    if (!hasSuper) {
      users.add(AppUser(
        id: 'usr_super_owner_v1',
        username: superAdminUsername,
        displayName: 'المشرف العام',
        email: superAdminEmail,
        roleId: 'admin',
        salt: _superSalt,
        passwordHash: _superHash,
        active: true,
        createdAt: DateTime.now().toIso8601String(),
      ));
      await _saveUsers(prefs, users);
    }

    AppSettings settings = const AppSettings();
    final rawSettings = prefs.getString(_settingsKey);
    if (rawSettings != null && rawSettings.isNotEmpty) {
      try {
        settings = AppSettings.fromJson(
          Map<String, dynamic>.from(jsonDecode(rawSettings) as Map),
        );
      } catch (_) {
        settings = const AppSettings();
      }
    }

    final sessionId = prefs.getString(_sessionKey);
    AppUser? current;
    for (final user in users) {
      if (user.id == sessionId && user.active) {
        current = user;
        break;
      }
    }

    return AuthSnapshot(
      users: users,
      roles: roles,
      settings: settings,
      currentUser: current,
    );
  }

  Future<void> saveUsers(List<AppUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await _saveUsers(prefs, users);
  }

  Future<void> saveRoles(List<AppRole> roles) async {
    final prefs = await SharedPreferences.getInstance();
    await _saveRoles(prefs, roles);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<void> saveSession(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (userId == null || userId.isEmpty) {
      await prefs.remove(_sessionKey);
    } else {
      await prefs.setString(_sessionKey, userId);
    }
  }

  Future<void> _saveUsers(SharedPreferences prefs, List<AppUser> users) async {
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  Future<void> _saveRoles(SharedPreferences prefs, List<AppRole> roles) async {
    await prefs.setString(
      _rolesKey,
      jsonEncode(roles.map((r) => r.toJson()).toList()),
    );
  }
}
