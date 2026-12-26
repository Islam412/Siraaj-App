import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/auth/auth_models.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/ui/appearance_models.dart';
import '../../../core/ui/appearance_providers.dart';
import '../../azkar/data/azkar_data.dart';
import '../../hadith/data/hadith_data.dart';

class _AdminPalette {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color text;
  final Color muted;
  final Color appBar;
  final Color gold;
  final Color blue;

  const _AdminPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.text,
    required this.muted,
    required this.appBar,
    required this.gold,
    required this.blue,
  });

  factory _AdminPalette.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return _AdminPalette(
      isDark: isDark,
      bg: isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8),
      surface: isDark ? const Color(0xFF132033) : Colors.white,
      text: isDark ? Colors.white : const Color(0xFF1A1A1A),
      muted: isDark ? Colors.white70 : const Color(0xFF5A5A5A),
      appBar: isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8),
      gold: const Color(0xFFB8922A),
      blue: const Color(0xFF1565A8),
    );
  }
}

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _contentSection = 0;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final content = ref.watch(contentProvider);
    final p = _AdminPalette.of(context);

    final tabs = <_AdminTab>[
      _AdminTab(
        label: 'نظرة عامة',
        icon: Icons.dashboard_rounded,
        builder: (_) => _buildOverview(context, auth, content, p),
      ),
      if (auth.can(Permissions.manageUsers))
        _AdminTab(
          label: 'المستخدمون',
          icon: Icons.people_alt_rounded,
          builder: (_) => _buildUsers(context, auth, p),
        ),
      if (auth.can(Permissions.manageRoles))
        _AdminTab(
          label: 'الأدوار والصلاحيات',
          icon: Icons.admin_panel_settings_rounded,
          builder: (_) => _buildRoles(context, auth, p),
        ),
      if (auth.can(Permissions.manageContent))
        _AdminTab(
          label: 'المحتوى',
          icon: Icons.library_add_rounded,
          builder: (_) => _buildContent(context, content, p),
        ),
      if (auth.can(Permissions.manageUi))
        _AdminTab(
          label: 'الواجهة والأيقونات',
          icon: Icons.palette_rounded,
          builder: (_) => _buildUiConfig(context, p),
        ),
      if (auth.can(Permissions.manageSettings))
        _AdminTab(
          label: 'الإعدادات',
          icon: Icons.settings_rounded,
          builder: (_) => _buildSettings(context, auth, p),
        ),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: p.bg,
        appBar: AppBar(
          backgroundColor: p.appBar,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          title: const ResponsiveAppBarTitle(
            title: 'لوحة التحكم',
            fontSize: 20,
          ),
          actions: [
            IconButton(
              tooltip: 'المزامنة والحالة',
              icon: const Icon(Icons.sync_rounded, color: Color(0xFFD4AC4E)),
              onPressed: () => context.push('/sync'),
            ),
            IconButton(
              tooltip: p.isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
              icon: Icon(
                p.isDark ? Icons.light_mode : Icons.dark_mode,
                color: const Color(0xFFD4AC4E),
              ),
              onPressed: () =>
                  ref.read(themeModeProvider.notifier).toggleTheme(),
            ),
            IconButton(
              tooltip: 'تسجيل الخروج من لوحة التحكم',
              icon: const Icon(Icons.logout_rounded),
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
              },
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: const Color(0xFFD4AC4E),
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle:
                GoogleFonts.amiri(fontSize: 14.5, fontWeight: FontWeight.bold),
            unselectedLabelStyle: GoogleFonts.amiri(fontSize: 14),
            tabs: tabs
                .map(
                  (t) => Tab(
                    icon: Icon(t.icon, size: 20),
                    text: t.label,
                    height: 64,
                  ),
                )
                .toList(),
          ),
        ),
        body: TabBarView(
          children: tabs.map((t) => t.builder(context)).toList(),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Shared building blocks
  // -------------------------------------------------------------------------

  Widget _sectionHeader({
    required BuildContext context,
    required _AdminPalette p,
    required String title,
    String? subtitle,
    Widget? action,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.amiri(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: p.text,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.amiri(
                        fontSize: 13.5, color: p.muted, height: 1.5),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 10),
            action,
          ],
        ],
      ),
    );
  }

  Widget _card(
    _AdminPalette p, {
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 10),
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: p.isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFE2E6ED),
        ),
      ),
      child: child,
    );
  }

  void _toast(BuildContext context, String message, {bool error = false}) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.amiri(fontSize: 15)),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Overview
  // -------------------------------------------------------------------------

  Widget _buildOverview(
    BuildContext context,
    AuthState auth,
    ContentState content,
    _AdminPalette p,
  ) {
    final user = auth.currentUser;
    final role = auth.currentRole ?? AppRole.regularRole();
    final contentCount = content.announcements.length +
        content.hadiths.length +
        content.azkar.length;
    final builtInHadiths =
        HadithData.categories.fold<int>(0, (sum, c) => sum + c.hadiths.length);
    final builtInAzkar =
        AzkarData.categories.fold<int>(0, (sum, c) => sum + c.azkar.length);

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(14, 14, 14, 4),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.isDark
                  ? const [Color(0xFF1E3A5F), Color(0xFF0E2A3F)]
                  : const [Color(0xFF1565A8), Color(0xFF2B86D1)],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  (user?.displayName.isNotEmpty ?? false)
                      ? user!.displayName.characters.first
                      : 'م',
                  style: GoogleFonts.amiri(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أهلاً ${user?.displayName ?? 'بك'}',
                      style: GoogleFonts.amiri(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'دورك الحالي: ${role.name}',
                      style: GoogleFonts.amiri(
                        fontSize: 13.5,
                        color: const Color(0xFFF1DBA8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _sectionHeader(
          context: context,
          p: p,
          title: 'كل بيانات التطبيق',
          subtitle:
              'ملخص مباشر لكل البيانات المحفوظة: المستخدمون، الأدوار، المحتوى الأساسي والمضاف.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 720
                  ? 4
                  : constraints.maxWidth >= 380
                      ? 2
                      : 2;
              final width = (constraints.maxWidth - (cols - 1) * 10) / cols;
              final items = [
                (
                  'المستخدمون',
                  '${auth.users.length}',
                  Icons.people_alt_rounded,
                  p.blue
                ),
                (
                  'الحسابات النشطة',
                  '${auth.activeUsers}',
                  Icons.verified_user_rounded,
                  Colors.green
                ),
                (
                  'الأدوار',
                  '${auth.roles.length}',
                  Icons.admin_panel_settings_rounded,
                  p.gold
                ),
                (
                  'الصلاحيات',
                  '${Permissions.all.length}',
                  Icons.key_rounded,
                  Colors.teal
                ),
                (
                  'الإعلانات',
                  '${content.announcements.length}',
                  Icons.campaign_rounded,
                  Colors.orange
                ),
                (
                  'أحاديث مضافة',
                  '${content.hadiths.length}',
                  Icons.bookmark_add_rounded,
                  Colors.purple
                ),
                (
                  'أذكار مضافة',
                  '${content.azkar.length}',
                  Icons.auto_awesome,
                  Colors.pink
                ),
                (
                  'إجمالي المضاف',
                  '$contentCount',
                  Icons.add_box_rounded,
                  Colors.indigo
                ),
                (
                  'أقسام الأحاديث',
                  '${HadithData.categories.length}',
                  Icons.category_rounded,
                  p.blue
                ),
                (
                  'أحاديث أصلية',
                  '$builtInHadiths',
                  Icons.menu_book_rounded,
                  p.gold
                ),
                (
                  'أقسام الأذكار',
                  '${AzkarData.categories.length}',
                  Icons.grid_view_rounded,
                  p.blue
                ),
                (
                  'أذكار أصلية',
                  '$builtInAzkar',
                  Icons.favorite_rounded,
                  Colors.green
                ),
              ];
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: items.map((it) {
                  return SizedBox(
                    width: width,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: p.isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xFFE2E6ED),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(it.$3, color: it.$4, size: 23),
                          const SizedBox(height: 8),
                          Text(
                            it.$2,
                            style: GoogleFonts.amiri(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: p.text,
                            ),
                          ),
                          Text(
                            it.$1,
                            style:
                                GoogleFonts.amiri(fontSize: 13, color: p.muted),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
        _sectionHeader(
          context: context,
          p: p,
          title: 'الأدوار وصلاحياتها',
          subtitle: 'كل دور وعدد الصلاحيات والمستخدمين التابعين له.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: auth.roles.map((r) {
              final count = auth.users.where((u) => u.roleId == r.id).length;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: p.isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : const Color(0xFFE2E6ED),
                  ),
                ),
                child: Text(
                  '${r.name} · ${r.permissions.length} صلاحية · $count مستخدم',
                  style: GoogleFonts.amiri(fontSize: 12.5, color: p.text),
                ),
              );
            }).toList(),
          ),
        ),
        _sectionHeader(
          context: context,
          p: p,
          title: 'صلاحيات المستخدم العادي',
          subtitle:
              'أي حساب جديد يُسجّل في التطبيق يحصل على دور "مستخدم عادي" الذي يشاهد كل المحتوى فقط، '
              'ولا يستطيع إضافة أو حذف أو إدارة المستخدمين. يمكنك تعديل صلاحيات الدور من تبويب الأدوار.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _card(
            p,
            child: Row(
              children: [
                const Icon(Icons.visibility_rounded, color: Color(0xFF1565A8)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'عدد صلاحيات المشاهدة الأساسية: ${Permissions.viewOnlyKeys.length} صلاحية',
                    style: GoogleFonts.amiri(fontSize: 14.5, color: p.text),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (auth.settings.allowSignup)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
            child: _card(
              p,
              child: Row(
                children: [
                  const Icon(Icons.person_add_alt_1_rounded,
                      color: Color(0xFF2E7D32)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'التسجيل الذاتي مفعّل: أي زائر يمكنه إنشاء حساب عادي بصلاحيات مشاهدة فقط.',
                      style: GoogleFonts.amiri(
                          fontSize: 13.5, color: p.muted, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Users tab
  // -------------------------------------------------------------------------

  Widget _buildUsers(BuildContext context, AuthState auth, _AdminPalette p) {
    final users = [...auth.users]..sort((a, b) {
        final rankA = a.roleId == 'admin' ? 0 : 1;
        final rankB = b.roleId == 'admin' ? 0 : 1;
        return rankA.compareTo(rankB);
      });

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionHeader(
          context: context,
          p: p,
          title: 'المستخدمون',
          subtitle:
              'أضف حسابات، غيّر الأدوار، أوقف/فعّل، أعد تعيين كلمة المرور، أو احذف الحسابات.',
          action: ElevatedButton.icon(
            onPressed: () => _openUserDialog(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text('إضافة',
                style: GoogleFonts.amiri(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: p.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
            ),
          ),
        ),
        ...users.map((u) {
          final role = auth.roleFor(u.roleId);
          final isSelf = auth.currentUser?.id == u.id;
          return Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: _card(
              p,
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 21,
                        backgroundColor:
                            p.blue.withValues(alpha: p.isDark ? 0.35 : 0.14),
                        child: Text(
                          (u.displayName.isNotEmpty
                                  ? u.displayName
                                  : u.username)
                              .characters
                              .first,
                          style: GoogleFonts.amiri(
                            fontWeight: FontWeight.bold,
                            color: p.isDark ? Colors.white : p.blue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    u.displayName.isNotEmpty
                                        ? u.displayName
                                        : u.username,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.amiri(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                                if (isSelf) ...[
                                  const SizedBox(width: 6),
                                  _badge('أنت', p.gold, p),
                                ],
                              ],
                            ),
                            Text(
                              '@${u.username}${u.email.isNotEmpty ? ' · ${u.email}' : ''}',
                              style: GoogleFonts.amiri(
                                  fontSize: 12.5, color: p.muted),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'تعديل',
                        icon: Icon(Icons.edit_outlined, color: p.blue),
                        onPressed: () => _openUserDialog(context, user: u),
                      ),
                      if (!isSelf)
                        IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: Colors.redAccent),
                          onPressed: () => _confirmDeleteUser(context, u),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _badge(role.name, p.blue, p),
                      _badge(u.active ? 'نشط' : 'موقوف',
                          u.active ? Colors.green : Colors.red, p),
                      _badge('${role.permissions.length} صلاحية', p.gold, p),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _badge(String text, Color color, _AdminPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: p.isDark ? 0.24 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: GoogleFonts.amiri(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: p.isDark ? Colors.white : color,
        ),
      ),
    );
  }

  Future<void> _openUserDialog(BuildContext context, {AppUser? user}) async {
    final auth = ref.read(authProvider);
    final isEdit = user != null;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _UserFormDialog(
        user: user,
        roles: auth.roles,
        onSubmit: (data) async {
          final notifier = ref.read(authProvider.notifier);
          try {
            if (isEdit) {
              await notifier.updateUser(
                user.id,
                displayName: data['displayName'],
                email: data['email'],
                roleId: data['roleId'],
                active: data['active'] == '1',
                newPassword:
                    (data['password'] ?? '').isEmpty ? null : data['password'],
              );
            } else {
              await notifier.createUser(
                username: data['username'] ?? '',
                password: data['password'] ?? '',
                displayName: data['displayName'] ?? '',
                email: data['email'] ?? '',
                roleId: data['roleId'] ?? 'user',
              );
            }
            return null;
          } on AuthException catch (e) {
            return e.message;
          } catch (_) {
            return 'حدث خطأ غير متوقع';
          }
        },
        onDone: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (result == true && context.mounted) {
      _toast(context, isEdit ? 'تم تحديث المستخدم' : 'تم إنشاء المستخدم');
    }
  }

  Future<void> _confirmDeleteUser(BuildContext context, AppUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text('حذف المستخدم',
            style: GoogleFonts.amiri(fontWeight: FontWeight.bold)),
        content: Text(
          'هل تريد حذف الحساب @${user.username} نهائياً؟',
          style: GoogleFonts.amiri(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: GoogleFonts.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'حذف',
              style: GoogleFonts.amiri(
                  color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(authProvider.notifier).deleteUser(user.id);
      if (context.mounted) _toast(context, 'تم حذف المستخدم');
    } on AuthException catch (e) {
      if (context.mounted) _toast(context, e.message, error: true);
    }
  }

  // -------------------------------------------------------------------------
  // Roles tab
  // -------------------------------------------------------------------------

  Widget _buildRoles(BuildContext context, AuthState auth, _AdminPalette p) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionHeader(
          context: context,
          p: p,
          title: 'الأدوار والصلاحيات',
          subtitle: 'أنشئ أدواراً وحدد لكل دور الصلاحيات التي يراها أو يديرها.',
          action: ElevatedButton.icon(
            onPressed: () => _openRoleDialog(context, role: null),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text('دور جديد',
                style: GoogleFonts.amiri(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: p.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
            ),
          ),
        ),
        ...auth.roles.map((role) {
          final assigned = auth.users.where((u) => u.roleId == role.id).length;
          return Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: _card(
              p,
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: p.gold.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          role.id == 'admin'
                              ? Icons.shield_rounded
                              : role.id == 'user'
                                  ? Icons.person_rounded
                                  : Icons.groups_rounded,
                          color: p.gold,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    role.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.amiri(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                                if (role.builtIn) ...[
                                  const SizedBox(width: 6),
                                  _badge('أساسي', p.gold, p),
                                ],
                              ],
                            ),
                            Text(
                              role.description.isEmpty
                                  ? 'بدون وصف'
                                  : role.description,
                              style: GoogleFonts.amiri(
                                  fontSize: 12.5, color: p.muted),
                            ),
                          ],
                        ),
                      ),
                      if (role.id != 'admin')
                        IconButton(
                          tooltip: 'تعديل',
                          icon: Icon(Icons.edit_outlined, color: p.blue),
                          onPressed: () => _openRoleDialog(context, role: role),
                        ),
                      if (!role.builtIn)
                        IconButton(
                          tooltip: 'حذف الدور',
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: Colors.redAccent),
                          onPressed: () => _deleteRole(context, role),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _badge('${role.permissions.length} صلاحية', p.blue, p),
                      _badge('$assigned مستخدم', p.gold, p),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _openRoleDialog(BuildContext context,
      {required AppRole? role}) async {
    final isNew = role == null;
    final draft = role ?? ref.read(authProvider.notifier).createEmptyRole();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _RoleFormDialog(
        initial: draft,
        isNew: isNew,
        onSubmit: (updated) async {
          try {
            await ref.read(authProvider.notifier).saveRole(updated);
            return null;
          } on AuthException catch (e) {
            return e.message;
          } catch (_) {
            return 'تعذر حفظ الدور';
          }
        },
        onDone: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (result == true && context.mounted) {
      _toast(context, isNew ? 'تم إنشاء الدور' : 'تم تحديث الدور');
    }
  }

  Future<void> _deleteRole(BuildContext context, AppRole role) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text('حذف الدور',
            style: GoogleFonts.amiri(fontWeight: FontWeight.bold)),
        content: Text(
          'سيتم حذف دور "${role.name}" ونقل أي مستخدمين عليه إلى دور "مستخدم عادي".',
          style: GoogleFonts.amiri(fontSize: 15, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: GoogleFonts.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'حذف',
              style: GoogleFonts.amiri(
                  color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(authProvider.notifier).deleteRole(role.id);
      if (context.mounted) _toast(context, 'تم حذف الدور');
    } on AuthException catch (e) {
      if (context.mounted) _toast(context, e.message, error: true);
    }
  }

  // -------------------------------------------------------------------------
  // Content tab
  // -------------------------------------------------------------------------

  Widget _buildContent(
      BuildContext context, ContentState content, _AdminPalette p) {
    final labels = [
      'الإعلانات والتذكيرات',
      'الأحاديث المضافة',
      'الأذكار المضافة'
    ];
    int countFor(int index) => index == 0
        ? content.announcements.length
        : index == 1
            ? content.hadiths.length
            : content.azkar.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionHeader(
          context: context,
          p: p,
          title: 'إدارة المحتوى',
          subtitle:
              'أضف أو احذف محتوى يظهر فوراً للمستخدمين داخل التطبيق (بدون إنترنت).',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(labels.length, (i) {
              final selected = _contentSection == i;
              return GestureDetector(
                onTap: () => setState(() => _contentSection = i),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(
                    color: selected
                        ? p.blue
                        : (p.isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.white),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: selected
                          ? p.blue
                          : (p.isDark
                              ? Colors.white.withValues(alpha: 0.10)
                              : const Color(0xFFDDE2EA)),
                    ),
                  ),
                  child: Text(
                    '${labels[i]} (${countFor(i)})',
                    style: GoogleFonts.amiri(
                      fontSize: 13.5,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                      color: selected ? Colors.white : p.text,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElevatedButton.icon(
              onPressed: () => _openContentDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                _contentSection == 0
                    ? 'إضافة إعلان / تذكير'
                    : _contentSection == 1
                        ? 'إضافة حديث'
                        : 'إضافة ذكر',
                style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.blue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
              ),
            ),
          ),
        ),
        if (_contentSection == 0)
          ..._buildAnnouncementList(context, content, p)
        else if (_contentSection == 1)
          ..._buildCustomHadithList(context, content, p)
        else
          ..._buildCustomZikrList(context, content, p),
      ],
    );
  }

  List<Widget> _buildAnnouncementList(
    BuildContext context,
    ContentState content,
    _AdminPalette p,
  ) {
    if (content.announcements.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: _card(
            p,
            child: Text(
              'لا توجد إعلانات مضافة بعد. أضف تذكيراً ليظهر في الصفحة الرئيسية.',
              style: GoogleFonts.amiri(fontSize: 14, color: p.muted),
            ),
          ),
        ),
      ];
    }
    return content.announcements.map((a) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: _card(
          p,
          margin: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a['emoji'] ?? '📣', style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a['title'] ?? '',
                      style: GoogleFonts.amiri(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      a['body'] ?? '',
                      style: GoogleFonts.amiri(
                          fontSize: 13.5, color: p.muted, height: 1.55),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تعديل',
                    icon: const Icon(Icons.edit_outlined,
                        color: Color(0xFF1565A8)),
                    onPressed: () => _openContentDialog(context, existing: a),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.redAccent),
                    onPressed: () => _deleteContent(context, () async {
                      await ref
                          .read(contentProvider.notifier)
                          .deleteAnnouncement(a['id'] ?? '');
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildCustomHadithList(
    BuildContext context,
    ContentState content,
    _AdminPalette p,
  ) {
    if (content.hadiths.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: _card(
            p,
            child: Text(
              'لا توجد أحاديث مضافة. الأحاديث المضافة تظهر داخل شاشة الأحاديث النبوية.',
              style: GoogleFonts.amiri(fontSize: 14, color: p.muted),
            ),
          ),
        ),
      ];
    }
    return content.hadiths.map((h) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: _card(
          p,
          margin: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.menu_book_rounded, color: Color(0xFFB8922A)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((h['title'] ?? '').isNotEmpty)
                      Text(
                        h['title']!,
                        style: GoogleFonts.amiri(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: p.text,
                        ),
                      ),
                    Text(
                      h['text'] ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.amiri(
                          fontSize: 13.5, color: p.muted, height: 1.55),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${h['narrator'] ?? ''} · ${h['source'] ?? ''}',
                      style: GoogleFonts.amiri(fontSize: 12, color: p.gold),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تعديل',
                    icon: const Icon(Icons.edit_outlined,
                        color: Color(0xFF1565A8)),
                    onPressed: () => _openContentDialog(context, existing: h),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.redAccent),
                    onPressed: () => _deleteContent(context, () async {
                      await ref
                          .read(contentProvider.notifier)
                          .deleteHadith(h['id'] ?? '');
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildCustomZikrList(
    BuildContext context,
    ContentState content,
    _AdminPalette p,
  ) {
    if (content.azkar.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: _card(
            p,
            child: Text(
              'لا توجد أذكار مضافة. الذكر المضاف يظهر في شاشة أذكار اليوم ضمن "أذكار مضافة".',
              style: GoogleFonts.amiri(fontSize: 14, color: p.muted),
            ),
          ),
        ),
      ];
    }
    return content.azkar.map((z) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: _card(
          p,
          margin: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.auto_awesome, color: Color(0xFFB8922A)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${z['text'] ?? ''} (${z['count'] ?? '1'} مرات)',
                      style: GoogleFonts.amiri(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      z['arabic'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.amiri(
                          fontSize: 13.5, color: p.muted, height: 1.55),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تعديل',
                    icon: const Icon(Icons.edit_outlined,
                        color: Color(0xFF1565A8)),
                    onPressed: () => _openContentDialog(context, existing: z),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.redAccent),
                    onPressed: () => _deleteContent(context, () async {
                      await ref
                          .read(contentProvider.notifier)
                          .deleteZikr(z['id'] ?? '');
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Future<void> _deleteContent(
      BuildContext context, Future<void> Function() action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text('حذف العنصر',
            style: GoogleFonts.amiri(fontWeight: FontWeight.bold)),
        content: Text('هل تريد حذف هذا العنصر من المحتوى؟',
            style: GoogleFonts.amiri(fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: GoogleFonts.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'حذف',
              style: GoogleFonts.amiri(
                  color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await action();
    if (context.mounted) _toast(context, 'تم حذف العنصر');
  }

  Future<void> _openContentDialog(BuildContext context,
      {Map<String, String>? existing}) async {
    final isEdit = existing != null;
    List<_FieldSpec> fields;
    String title;
    String addLabel;
    Future<void> Function(Map<String, String>)? save;

    if (_contentSection == 0) {
      title = isEdit ? 'تعديل الإعلان / التذكير' : 'إضافة إعلان / تذكير';
      addLabel = isEdit ? 'حفظ التعديل' : 'نشر الإعلان';
      fields = const [
        _FieldSpec(key: 'emoji', label: 'رمز تعبيري (اختياري)', hint: '📣'),
        _FieldSpec(key: 'title', label: 'العنوان', required: true),
        _FieldSpec(
            key: 'body', label: 'نص التذكير', maxLines: 3, required: true),
      ];
      save = (data) {
        final notifier = ref.read(contentProvider.notifier);
        if (isEdit) {
          return notifier.updateAnnouncement(
            existing['id'] ?? '',
            title: data['title'] ?? '',
            body: data['body'] ?? '',
            emoji: data['emoji'] ?? '📣',
          );
        }
        return notifier.addAnnouncement(
          title: data['title'] ?? '',
          body: data['body'] ?? '',
          emoji: data['emoji'] ?? '📣',
        );
      };
    } else if (_contentSection == 1) {
      title = isEdit ? 'تعديل الحديث' : 'إضافة حديث';
      addLabel = isEdit ? 'حفظ التعديل' : 'إضافة الحديث';
      fields = const [
        _FieldSpec(key: 'title', label: 'عنوان الحديث (اختياري)'),
        _FieldSpec(
            key: 'text', label: 'نص الحديث', maxLines: 4, required: true),
        _FieldSpec(key: 'narrator', label: 'الراوي', required: true),
        _FieldSpec(key: 'source', label: 'المصدر / التخريج', hint: 'متفق عليه'),
      ];
      save = (data) {
        final notifier = ref.read(contentProvider.notifier);
        if (isEdit) {
          return notifier.updateHadith(
            existing['id'] ?? '',
            title: data['title'] ?? '',
            text: data['text'] ?? '',
            narrator: data['narrator'] ?? '',
            source: data['source'] ?? '',
          );
        }
        return notifier.addHadith(
          title: data['title'] ?? '',
          text: data['text'] ?? '',
          narrator: data['narrator'] ?? '',
          source: data['source'] ?? '',
        );
      };
    } else {
      title = isEdit ? 'تعديل الذكر' : 'إضافة ذكر';
      addLabel = isEdit ? 'حفظ التعديل' : 'إضافة الذكر';
      fields = const [
        _FieldSpec(key: 'title', label: 'اسم الذكر', required: true),
        _FieldSpec(
            key: 'arabic', label: 'نص الذكر', maxLines: 4, required: true),
        _FieldSpec(
          key: 'count',
          label: 'عدد التكرار',
          hint: '1',
          keyboardType: TextInputType.number,
        ),
        _FieldSpec(key: 'virtue', label: 'الفضل (اختياري)', maxLines: 2),
      ];
      save = (data) {
        final notifier = ref.read(contentProvider.notifier);
        if (isEdit) {
          return notifier.updateZikr(
            existing['id'] ?? '',
            title: data['title'] ?? '',
            arabic: data['arabic'] ?? '',
            count: data['count'] ?? '1',
            virtue: data['virtue'] ?? '',
          );
        }
        return notifier.addZikr(
          title: data['title'] ?? '',
          arabic: data['arabic'] ?? '',
          count: data['count'] ?? '1',
          virtue: data['virtue'] ?? '',
        );
      };
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _FieldsFormDialog(
        title: title,
        submitLabel: addLabel,
        fields: fields,
        initialValues: existing,
        onSubmit: (data) async {
          await save!(data);
          return null;
        },
        onDone: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (result == true && context.mounted) {
      _toast(context, 'تمت الإضافة بنجاح');
    }
  }

  // -------------------------------------------------------------------------
  // Global UI config tab (icons + visibility broadcast to all devices)
  // -------------------------------------------------------------------------

  Widget _buildUiConfig(BuildContext context, _AdminPalette p) {
    final ui = ref.watch(globalUiConfigProvider);
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionHeader(
          context: context,
          p: p,
          title: 'الأيقونات والواجهة العامة',
          subtitle:
              'تحكّم في أيقونات الأقسام وإظهارها لجميع المستخدمين. تُزامن التغييرات تلقائياً مع كل الأجهزة والنسخ المتصلة. '
              'أي مستخدم يستطيع بعدها إخفاء أقسام إضافية أو ترتيبها لحسابه فقط.',
          action: OutlinedButton.icon(
            onPressed: ui.hiddenRoutes.isEmpty && ui.iconOverrides.isEmpty
                ? null
                : () async {
                    try {
                      await ref.read(globalUiConfigProvider.notifier).reset();
                      if (context.mounted) {
                        _toast(context, 'تمت إعادة الواجهة العامة للوضع الافتراضي');
                      }
                    } on AuthException catch (e) {
                      if (context.mounted) {
                        _toast(context, e.message, error: true);
                      }
                    }
                  },
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: Text('إعادة الضبط',
                style: GoogleFonts.amiri(fontWeight: FontWeight.bold)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _card(
            p,
            child: Row(
              children: [
                const Icon(Icons.public_rounded, color: Color(0xFF1565A8)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'المخفية عامّياً: ${ui.hiddenRoutes.length} · الأيقونات المخصصة: ${ui.iconOverrides.length}',
                    style: GoogleFonts.amiri(
                      fontSize: 13.5,
                      color: p.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ...kAppFeatures.map((feature) {
          final visible = ui.isVisible(feature.route);
          final icon = ui.iconFor(feature.route, feature.iconAsset);
          final overridden = ui.iconOverrides.containsKey(feature.route);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _card(
              p,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      icon,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 44,
                        height: 44,
                        color: p.gold.withValues(alpha: 0.15),
                        child: Icon(Icons.auto_stories_rounded, color: p.gold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          feature.title,
                          style: GoogleFonts.amiri(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: p.text,
                          ),
                        ),
                        Text(
                          '${feature.route}${overridden ? ' · أيقونة مخصصة' : ''}',
                          textDirection: TextDirection.ltr,
                          style: GoogleFonts.amiri(
                            fontSize: 11.5,
                            color: p.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'اختيار أيقونة',
                    icon: const Icon(Icons.image_search_rounded),
                    color: p.blue,
                    onPressed: () => _pickFeatureIcon(context, feature),
                  ),
                  if (overridden)
                    IconButton(
                      tooltip: 'استعادة الأيقونة الافتراضية',
                      icon: const Icon(Icons.settings_backup_restore_rounded),
                      color: p.muted,
                      onPressed: () async {
                        try {
                          await ref
                              .read(globalUiConfigProvider.notifier)
                              .setIcon(feature.route, null);
                        } on AuthException catch (e) {
                          if (context.mounted) {
                            _toast(context, e.message, error: true);
                          }
                        }
                      },
                    ),
                  Switch(
                    activeColor: p.gold,
                    value: visible,
                    onChanged: (value) async {
                      try {
                        await ref
                            .read(globalUiConfigProvider.notifier)
                            .setVisibility(feature.route, value);
                        if (context.mounted) {
                          _toast(
                            context,
                            value
                                ? 'تم إظهار "${feature.title}" للجميع'
                                : 'تم إخفاء "${feature.title}" عن جميع المستخدمين',
                          );
                        }
                      } on AuthException catch (e) {
                        if (context.mounted) {
                          _toast(context, e.message, error: true);
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _pickFeatureIcon(
    BuildContext context,
    AppFeature feature,
  ) async {
    final ui = ref.read(globalUiConfigProvider);
    final chosen = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final p = _AdminPalette.of(dialogContext);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: p.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520, maxHeight: 580),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'أيقونة قسم ${feature.title}',
                      style: GoogleFonts.amiri(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اختر أيقونة تظهر لجميع المستخدمين على كل الأجهزة.',
                      style: GoogleFonts.amiri(fontSize: 12.5, color: p.muted),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: GridView.builder(
                        shrinkWrap: true,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.82,
                        ),
                        itemCount: kAppIconOptions.length,
                        itemBuilder: (context, index) {
                          final option = kAppIconOptions[index];
                          final selected =
                              ui.iconFor(feature.route, feature.iconAsset) ==
                                  option.asset;
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () =>
                                Navigator.pop(dialogContext, option.asset),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? p.gold.withValues(alpha: 0.16)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? p.gold
                                      : (p.isDark
                                          ? Colors.white.withValues(alpha: 0.12)
                                          : const Color(0xFFE1E6EE)),
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Image.asset(
                                      option.asset,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Icon(
                                        Icons.image_not_supported_outlined,
                                        color: p.muted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    option.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.amiri(
                                      fontSize: 11.5,
                                      color: p.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: Text('إلغاء',
                              style: GoogleFonts.amiri(
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, ''),
                          child: Text('استعادة الافتراضية',
                              style: GoogleFonts.amiri(
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (chosen == null) return;
    try {
      await ref
          .read(globalUiConfigProvider.notifier)
          .setIcon(feature.route, chosen.isEmpty ? null : chosen);
      if (context.mounted) {
        _toast(context, 'تم حفظ أيقونة القسم وستُزامن لكل الأجهزة');
      }
    } on AuthException catch (e) {
      if (context.mounted) _toast(context, e.message, error: true);
    }
  }

  // -------------------------------------------------------------------------
  // Settings tab
  // -------------------------------------------------------------------------

  Widget _buildSettings(BuildContext context, AuthState auth, _AdminPalette p) {
    final allowSignup = auth.settings.allowSignup;
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionHeader(
          context: context,
          p: p,
          title: 'إعدادات التطبيق',
          subtitle:
              'إعدادات لوحة التحكم تُحفظ على هذا الجهاز. التغييرات تنعكس فوراً على شاشة الدخول والتطبيق.',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _card(
            p,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: p.gold,
              title: Text(
                'السماح بإنشاء حسابات جديدة',
                style: GoogleFonts.amiri(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: p.text,
                ),
              ),
              subtitle: Text(
                allowSignup
                    ? 'مفعّل: أي حساب جديد يحصل على دور "مستخدم عادي" صلاحيات مشاهدة فقط.'
                    : 'متوقف: لا يمكن للزوار إنشاء حسابات جديدة حالياً.',
                style: GoogleFonts.amiri(
                    fontSize: 13, color: p.muted, height: 1.5),
              ),
              value: allowSignup,
              onChanged: (value) async {
                try {
                  await ref.read(authProvider.notifier).updateSettings(
                        auth.settings.copyWith(allowSignup: value),
                      );
                  if (context.mounted) {
                    _toast(
                        context,
                        value
                            ? 'تم تفعيل التسجيل الذاتي'
                            : 'تم إيقاف التسجيل الذاتي');
                  }
                } on AuthException catch (e) {
                  if (context.mounted) _toast(context, e.message, error: true);
                }
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
          child: _card(
            p,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أمان المشرف',
                  style: GoogleFonts.amiri(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'غيّر كلمة مرور حساب المشرف أو بياناته من تبويب المستخدمون (زر التعديل بجانب حسابك). '
                  'كلمة المرور الافتراضية لأول تشغيل: admin / admin123.',
                  style: GoogleFonts.amiri(
                      fontSize: 13.5, color: p.muted, height: 1.6),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    final me = ref.read(authProvider).currentUser;
                    if (me != null) _openUserDialog(context, user: me);
                  },
                  icon: const Icon(Icons.manage_accounts_rounded),
                  label: Text(
                    'تعديل حسابي',
                    style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.blue,
                    side: BorderSide(color: p.blue.withValues(alpha: 0.6)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22)),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _card(
            p,
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Color(0xFFB8922A)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'البيانات (الحسابات، الأدوار، المحتوى المضاف) محفوظة محلياً على الجهاز. '
                    'لنوع الحساب: مشرف عام (كل الصلاحيات) ومستخدم عادي (مشاهدة فقط) وأدوار مخصصة تضيفها أنت.',
                    style: GoogleFonts.amiri(
                        fontSize: 13, color: p.muted, height: 1.55),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminTab {
  final String label;
  final IconData icon;
  final Widget Function(BuildContext context) builder;

  const _AdminTab({
    required this.label,
    required this.icon,
    required this.builder,
  });
}

class _FieldSpec {
  final String key;
  final String label;
  final String? hint;
  final int maxLines;
  final bool required;
  final TextInputType? keyboardType;

  const _FieldSpec({
    required this.key,
    required this.label,
    this.hint,
    this.maxLines = 1,
    this.required = false,
    this.keyboardType,
  });
}

/// Generic form dialog used by the content tab and role creation.
class _FieldsFormDialog extends StatefulWidget {
  final String title;
  final String submitLabel;
  final List<_FieldSpec> fields;
  final Map<String, String>? initialValues;
  final Future<String?> Function(Map<String, String>) onSubmit;
  final VoidCallback onDone;

  const _FieldsFormDialog({
    required this.title,
    required this.submitLabel,
    required this.fields,
    this.initialValues,
    required this.onSubmit,
    required this.onDone,
  });

  @override
  State<_FieldsFormDialog> createState() => _FieldsFormDialogState();
}

class _FieldsFormDialogState extends State<_FieldsFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final f in widget.fields)
        f.key: TextEditingController(text: widget.initialValues?[f.key] ?? ''),
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final data = {
      for (final f in widget.fields) f.key: _controllers[f.key]!.text.trim(),
    };
    final err = await widget.onSubmit(data);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
      return;
    }
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final p = _AdminPalette.of(context);
    return AlertDialog(
      backgroundColor: p.surface,
      title: Text(
        widget.title,
        style: GoogleFonts.amiri(
            fontSize: 20, fontWeight: FontWeight.bold, color: p.text),
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 420),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: GoogleFonts.amiri(
                        color: Colors.redAccent, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                ],
                for (final f in widget.fields) ...[
                  TextFormField(
                    controller: _controllers[f.key],
                    maxLines: f.maxLines,
                    keyboardType: f.keyboardType,
                    style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                    decoration: InputDecoration(
                      labelText: f.label,
                      hintText: f.hint,
                      labelStyle: GoogleFonts.amiri(fontSize: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) {
                      if (f.required && (v == null || v.trim().isEmpty)) {
                        return 'هذا الحقل مطلوب';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text('إلغاء', style: GoogleFonts.amiri()),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: p.blue,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
          child: Text(
            _saving ? 'جارٍ الحفظ...' : widget.submitLabel,
            style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

/// Create / edit user dialog.
class _UserFormDialog extends StatefulWidget {
  final AppUser? user;
  final List<AppRole> roles;
  final Future<String?> Function(Map<String, String>) onSubmit;
  final VoidCallback onDone;

  const _UserFormDialog({
    required this.user,
    required this.roles,
    required this.onSubmit,
    required this.onDone,
  });

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _username;
  late final TextEditingController _displayName;
  late final TextEditingController _email;
  late final TextEditingController _password;
  late String _roleId;
  late bool _active;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.user != null;

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    _username = TextEditingController(text: u?.username ?? '');
    _displayName = TextEditingController(text: u?.displayName ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _password = TextEditingController();
    _roleId = u?.roleId ?? 'user';
    _active = u?.active ?? true;
    if (!widget.roles.any((r) => r.id == _roleId)) _roleId = 'user';
  }

  @override
  void dispose() {
    _username.dispose();
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final data = {
      'username': _username.text.trim(),
      'displayName': _displayName.text.trim(),
      'email': _email.text.trim(),
      'password': _password.text,
      'roleId': _roleId,
      'active': _active ? '1' : '0',
    };
    final err = await widget.onSubmit(data);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
      return;
    }
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final p = _AdminPalette.of(context);
    return AlertDialog(
      backgroundColor: p.surface,
      title: Text(
        _isEdit ? 'تعديل المستخدم' : 'إضافة مستخدم',
        style: GoogleFonts.amiri(
            fontSize: 20, fontWeight: FontWeight.bold, color: p.text),
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 430),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: GoogleFonts.amiri(
                        color: Colors.redAccent, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                ],
                if (!_isEdit) ...[
                  TextFormField(
                    controller: _username,
                    enabled: !_saving,
                    style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                    decoration: InputDecoration(
                      labelText: 'اسم المستخدم',
                      labelStyle: GoogleFonts.amiri(fontSize: 14),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) {
                      final value = (v ?? '').trim();
                      if (value.length < 2) return 'اسم المستخدم قصير جداً';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _displayName,
                  enabled: !_saving,
                  style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'الاسم المعروض',
                    labelStyle: GoogleFonts.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _email,
                  enabled: !_saving,
                  keyboardType: TextInputType.emailAddress,
                  style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني (اختياري)',
                    labelStyle: GoogleFonts.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _roleId,
                  isExpanded: true,
                  style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'الدور',
                    labelStyle: GoogleFonts.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  items: widget.roles
                      .map(
                        (r) => DropdownMenuItem(
                          value: r.id,
                          child: Text(
                            '${r.name} (${r.permissions.length} صلاحية)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving
                      ? null
                      : (value) {
                          if (value != null) setState(() => _roleId = value);
                        },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _password,
                  enabled: !_saving,
                  obscureText: true,
                  style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: _isEdit
                        ? 'كلمة مرور جديدة (اتركها فارغة لعدم التغيير)'
                        : 'كلمة المرور',
                    labelStyle: GoogleFonts.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) {
                    final value = v ?? '';
                    if (!_isEdit && value.length < 6) {
                      return 'كلمة المرور 6 أحرف على الأقل';
                    }
                    if (_isEdit && value.isNotEmpty && value.length < 6) {
                      return 'كلمة المرور 6 أحرف على الأقل';
                    }
                    return null;
                  },
                ),
                if (_isEdit) ...[
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: p.gold,
                    title: Text(
                      'الحساب نشط',
                      style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                    ),
                    value: _active,
                    onChanged:
                        _saving ? null : (v) => setState(() => _active = v),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text('إلغاء', style: GoogleFonts.amiri()),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: p.blue,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
          child: Text(
            _saving ? 'جارٍ الحفظ...' : 'حفظ',
            style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

/// Create / edit role dialog with permission checkboxes.
class _RoleFormDialog extends StatefulWidget {
  final AppRole initial;
  final bool isNew;
  final Future<String?> Function(AppRole) onSubmit;
  final VoidCallback onDone;

  const _RoleFormDialog({
    required this.initial,
    required this.isNew,
    required this.onSubmit,
    required this.onDone,
  });

  @override
  State<_RoleFormDialog> createState() => _RoleFormDialogState();
}

class _RoleFormDialogState extends State<_RoleFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final Set<String> _selected;
  bool _saving = false;
  String? _error;

  bool get _isAdminRole => widget.initial.id == 'admin';
  bool get _canEditName => !widget.initial.builtIn;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial.name);
    _description = TextEditingController(text: widget.initial.description);
    _selected = widget.initial.permissions.toSet();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving ||
        _isAdminRole ||
        !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final updated = widget.initial.copyWith(
      name: _canEditName ? _name.text.trim() : widget.initial.name,
      description: _description.text.trim(),
      permissions: _selected.toList(),
    );
    final err = await widget.onSubmit(updated);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _saving = false;
        _error = err;
      });
      return;
    }
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final p = _AdminPalette.of(context);
    final managePermissions =
        Permissions.all.where((e) => e.manage).toList(growable: false);
    final viewPermissions = Permissions.all
        .where((e) => !e.manage && e.key != Permissions.dashboardView)
        .toList(growable: false);

    Widget permissionTile(PermissionInfo info) {
      return CheckboxListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        activeColor: p.blue,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          info.ar,
          style: GoogleFonts.amiri(fontSize: 14, color: p.text),
        ),
        value: _selected.contains(info.key),
        onChanged: _saving || _isAdminRole
            ? null
            : (checked) {
                setState(() {
                  if (checked == true) {
                    _selected.add(info.key);
                  } else {
                    _selected.remove(info.key);
                  }
                });
              },
      );
    }

    return AlertDialog(
      backgroundColor: p.surface,
      title: Text(
        widget.isNew ? 'دور جديد' : 'تعديل الدور',
        style: GoogleFonts.amiri(
            fontSize: 20, fontWeight: FontWeight.bold, color: p.text),
      ),
      content: SizedBox(
        width: Responsive.dialogWidth(context, 460),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: GoogleFonts.amiri(
                        color: Colors.redAccent, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                ],
                if (_isAdminRole)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'دور المشرف العام يملك كل الصلاحيات دائماً ولا يمكن تعديله أو حذفه.',
                      style: GoogleFonts.amiri(
                          fontSize: 13, color: p.muted, height: 1.5),
                    ),
                  ),
                TextFormField(
                  controller: _name,
                  enabled: _canEditName && !_saving && !_isAdminRole,
                  style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'اسم الدور',
                    labelStyle: GoogleFonts.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) {
                    if (_canEditName && (v == null || v.trim().length < 2)) {
                      return 'اسم الدور مطلوب';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _description,
                  enabled: !_saving && !_isAdminRole,
                  maxLines: 2,
                  style: GoogleFonts.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'وصف مختصر (اختياري)',
                    labelStyle: GoogleFonts.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'صلاحيات الإدارة',
                  style: GoogleFonts.amiri(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: p.gold,
                  ),
                ),
                ...managePermissions.map(permissionTile),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'صلاحيات مشاهدة المحتوى',
                        style: GoogleFonts.amiri(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: p.gold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _saving || _isAdminRole
                          ? null
                          : () {
                              setState(() {
                                final allSelected = viewPermissions.every(
                                    (info) => _selected.contains(info.key));
                                for (final info in viewPermissions) {
                                  if (allSelected) {
                                    _selected.remove(info.key);
                                  } else {
                                    _selected.add(info.key);
                                  }
                                }
                              });
                            },
                      child: Text(
                        'تحديد الكل / إلغاء',
                        style: GoogleFonts.amiri(fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
                ...viewPermissions.map(permissionTile),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text('إلغاء', style: GoogleFonts.amiri()),
        ),
        if (!_isAdminRole)
          ElevatedButton(
            onPressed: _saving ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: p.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
            ),
            child: Text(
              _saving ? 'جارٍ الحفظ...' : 'حفظ الدور',
              style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}
