class PermissionInfo {
  final String key;
  final String ar;
  final String en;
  final bool manage;

  const PermissionInfo({
    required this.key,
    required this.ar,
    required this.en,
    this.manage = false,
  });
}

class Permissions {
  static const String dashboardView = 'dashboard.view';
  static const String manageUsers = 'manage_users';
  static const String manageRoles = 'manage_roles';
  static const String manageContent = 'manage_content';
  static const String manageSettings = 'manage_settings';
  static const String manageUi = 'manage_ui';

  static const String viewQuran = 'view_quran';
  static const String viewHadith = 'view_hadith';
  static const String viewAzkar = 'view_azkar';
  static const String viewDua = 'view_dua';
  static const String viewStories = 'view_stories';
  static const String viewCalendar = 'view_calendar';
  static const String viewZakat = 'view_zakat';
  static const String viewAsma = 'view_asma';
  static const String viewTasbih = 'view_tasbih';
  static const String viewPrayer = 'view_prayer';
  static const String viewQibla = 'view_qibla';
  static const String viewMuhasaba = 'view_muhasaba';
  static const String viewPodcast = 'view_podcast';
  static const String viewLectures = 'view_lectures';
  static const String viewBooks = 'view_books';
  static const String viewRadio = 'view_radio';
  static const String viewAssistant = 'view_assistant';

  static const List<PermissionInfo> all = [
    PermissionInfo(key: dashboardView, ar: 'دخول لوحة التحكم', en: 'Access dashboard', manage: true),
    PermissionInfo(key: manageUsers, ar: 'إدارة المستخدمين (إضافة/تعديل/حذف)', en: 'Manage users', manage: true),
    PermissionInfo(key: manageRoles, ar: 'إدارة الأدوار والصلاحيات', en: 'Manage roles & permissions', manage: true),
    PermissionInfo(key: manageContent, ar: 'إدارة المحتوى (رفع/إضافة/حذف)', en: 'Manage content', manage: true),
    PermissionInfo(key: manageSettings, ar: 'تعديل إعدادات التطبيق', en: 'Manage app settings', manage: true),
    PermissionInfo(key: manageUi, ar: 'تخصيص الأيقونات والواجهة العامة', en: 'Manage icons & global UI', manage: true),
    PermissionInfo(key: viewQuran, ar: 'مشاهدة القرآن والتفسير والتجويد', en: 'View Quran section'),
    PermissionInfo(key: viewHadith, ar: 'مشاهدة الأحاديث النبوية', en: 'View Hadith'),
    PermissionInfo(key: viewAzkar, ar: 'مشاهدة الأذكار', en: 'View Azkar'),
    PermissionInfo(key: viewDua, ar: 'مشاهدة الأدعية', en: 'View Duas'),
    PermissionInfo(key: viewStories, ar: 'مشاهدة قصص الأنبياء', en: 'View Stories'),
    PermissionInfo(key: viewCalendar, ar: 'مشاهدة التقويم الهجري', en: 'View Hijri calendar'),
    PermissionInfo(key: viewZakat, ar: 'مشاهدة قسم الزكاة', en: 'View Zakat'),
    PermissionInfo(key: viewAsma, ar: 'مشاهدة أسماء الله الحسنى', en: 'View 99 Names'),
    PermissionInfo(key: viewTasbih, ar: 'استخدام المسبحة', en: 'Use Tasbih'),
    PermissionInfo(key: viewPrayer, ar: 'مشاهدة مواقيت الصلاة', en: 'View Prayer times'),
    PermissionInfo(key: viewQibla, ar: 'مشاهدة القبلة', en: 'View Qibla'),
    PermissionInfo(key: viewMuhasaba, ar: 'مشاهدة محاسبة النفس', en: 'View Muhasaba'),
    PermissionInfo(key: viewPodcast, ar: 'مشاهدة البودكاست', en: 'View Podcast'),
    PermissionInfo(key: viewLectures, ar: 'مشاهدة المحاضرات', en: 'View Lectures'),
    PermissionInfo(key: viewBooks, ar: 'مشاهدة الكتب', en: 'View Books'),
    PermissionInfo(key: viewRadio, ar: 'مشاهدة الإذاعة', en: 'View Radio'),
    PermissionInfo(key: viewAssistant, ar: 'استخدام المساعد الذكي', en: 'Use AI Assistant'),
  ];

  static List<String> get allKeys => all.map((p) => p.key).toList();

  static List<String> get manageKeys => all
      .where((p) => p.manage && p.key != dashboardView)
      .map((p) => p.key)
      .toList();

  static List<String> get viewOnlyKeys =>
      all.where((p) => !p.manage && p.key != dashboardView).map((p) => p.key).toList();

  static PermissionInfo info(String key) => all.firstWhere(
        (p) => p.key == key,
        orElse: () => PermissionInfo(key: key, ar: key, en: key),
      );
}

class AppRole {
  final String id;
  final String name;
  final String description;
  final List<String> permissions;
  final bool builtIn;

  const AppRole({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
    this.builtIn = false,
  });

  bool get isAdmin => id == 'admin';

  AppRole copyWith({
    String? name,
    String? description,
    List<String>? permissions,
  }) {
    return AppRole(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      permissions: permissions ?? this.permissions,
      builtIn: builtIn,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'permissions': permissions,
        'builtIn': builtIn,
      };

  factory AppRole.fromJson(Map<String, dynamic> json) => AppRole(
        id: '${json['id'] ?? 'user'}',
        name: '${json['name'] ?? 'مستخدم عادي'}',
        description: '${json['description'] ?? ''}',
        permissions: (json['permissions'] is List)
            ? (json['permissions'] as List).map((e) => '$e').toList()
            : const [],
        builtIn: json['builtIn'] == true,
      );

  static AppRole adminRole() => AppRole(
        id: 'admin',
        name: 'مشرف عام',
        description: 'تحكم كامل في التطبيق والمستخدمين والمحتوى',
        permissions: Permissions.allKeys,
        builtIn: true,
      );

  static AppRole regularRole() => AppRole(
        id: 'user',
        name: 'مستخدم عادي',
        description: 'مشاهدة جميع محتوى التطبيق فقط',
        permissions: Permissions.viewOnlyKeys,
        builtIn: true,
      );
}

class AppUser {
  final String id;
  final String username;
  final String displayName;
  final String email;
  final String roleId;
  final String salt;
  final String passwordHash;
  final bool active;
  final String createdAt;

  const AppUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.email,
    required this.roleId,
    required this.salt,
    required this.passwordHash,
    required this.active,
    required this.createdAt,
  });

  AppUser copyWith({
    String? displayName,
    String? email,
    String? roleId,
    String? salt,
    String? passwordHash,
    bool? active,
  }) {
    return AppUser(
      id: id,
      username: username,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      roleId: roleId ?? this.roleId,
      salt: salt ?? this.salt,
      passwordHash: passwordHash ?? this.passwordHash,
      active: active ?? this.active,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'displayName': displayName,
        'email': email,
        'roleId': roleId,
        'salt': salt,
        'passwordHash': passwordHash,
        'active': active,
        'createdAt': createdAt,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: '${json['id'] ?? ''}',
        username: '${json['username'] ?? ''}',
        displayName: '${json['displayName'] ?? json['username'] ?? ''}',
        email: '${json['email'] ?? ''}',
        roleId: '${json['roleId'] ?? 'user'}',
        salt: '${json['salt'] ?? ''}',
        passwordHash: '${json['passwordHash'] ?? ''}',
        active: json['active'] != false,
        createdAt: '${json['createdAt'] ?? ''}',
      );
}

class AppSettings {
  final bool allowSignup;

  const AppSettings({this.allowSignup = true});

  AppSettings copyWith({bool? allowSignup}) =>
      AppSettings(allowSignup: allowSignup ?? this.allowSignup);

  Map<String, dynamic> toJson() => {'allowSignup': allowSignup};

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      AppSettings(allowSignup: json['allowSignup'] != false);
}

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}
