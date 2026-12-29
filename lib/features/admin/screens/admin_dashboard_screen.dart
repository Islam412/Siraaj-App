import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_models.dart';
import '../../../core/auth/auth_providers.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/ui/appearance_models.dart';
import '../../settings/widgets/appearance_widgets.dart';
import '../../../core/ui/appearance_providers.dart';
import '../../azkar/data/azkar_data.dart';
import '../../hadith/data/hadith_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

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
      bg: AppColors.scaffoldColor,
      surface: AppColors.surface,
      text: AppColors.text,
      muted: AppColors.muted,
      appBar: isDark ? AppColors.appBar : AppColors.primary,
      gold: AppColors.accent,
      blue: AppColors.primary,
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
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          centerTitle: true,
          title: const ResponsiveAppBarTitle(
            title: 'لوحة التحكم',
            fontSize: 20,
          ),
          actions: [
            IconButton(
              tooltip: 'المزامنة والحالة',
              icon: Icon(Icons.sync_rounded, color: AppColors.accentLight),
              onPressed: () => context.push('/sync'),
            ),
            IconButton(
              tooltip: p.isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
              icon: Icon(
                p.isDark ? Icons.light_mode : Icons.dark_mode,
                color: AppColors.accentLight,
              ),
              onPressed: () =>
                  ref.read(userUiPrefsProvider.notifier).toggleTheme(),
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
            indicatorColor: AppColors.accentLight,
            indicatorWeight: 3,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle:
                AppText.amiri(fontSize: 14.5, fontWeight: FontWeight.bold),
            unselectedLabelStyle: AppText.amiri(fontSize: 14),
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
                  style: AppText.amiri(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: p.text,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: AppText.amiri(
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
              : AppColors.border,
        ),
      ),
      child: child,
    );
  }

  void _toast(BuildContext context, String message, {bool error = false}) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: AppText.amiri(fontSize: 15)),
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
        content.azkar.length +
        content.libraryCount;
    final hadithCategoryCount = content.loaded
        ? content.hadithCategories.length
        : HadithData.categories.length;
    final builtInHadiths = content.loaded
        ? content.hadithLibrary.length
        : HadithData.categories.fold<int>(0, (sum, c) => sum + c.hadiths.length);
    final azkarCategoryCount = content.loaded
        ? content.azkarCategories.length
        : AzkarData.categories.length;
    final builtInAzkar = content.loaded
        ? content.azkarLibrary.length
        : AzkarData.categories.fold<int>(0, (sum, c) => sum + c.azkar.length);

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
                  ? [AppColors.appBar, AppColors.primaryDark]
                  : [AppColors.primary, AppColors.primaryLight],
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
                  style: AppText.amiri(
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
                      style: AppText.amiri(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'دورك الحالي: ${role.name}',
                      style: AppText.amiri(
                        fontSize: 13.5,
                        color: AppColors.accentSoft,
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
                  'إجمالي المحتوى',
                  '$contentCount',
                  Icons.add_box_rounded,
                  Colors.indigo
                ),
                (
                  'الكتب',
                  '${content.books.length}',
                  Icons.auto_stories_rounded,
                  p.gold
                ),
                (
                  'المحاضرات',
                  '${content.lectures.length}',
                  Icons.school_rounded,
                  p.blue
                ),
                (
                  'البودكاست',
                  '${content.podcasts.length}',
                  Icons.podcasts_rounded,
                  Colors.purple
                ),
                (
                  'الإذاعات',
                  '${content.radio.length}',
                  Icons.radio_rounded,
                  Colors.teal
                ),
                (
                  'القصص',
                  '${content.stories.length}',
                  Icons.auto_stories,
                  Colors.deepOrange
                ),
                (
                  'الفيديوهات',
                  '${content.videos.length}',
                  Icons.ondemand_video_rounded,
                  Colors.red
                ),
                (
                  'روابط التواصل',
                  '${content.contactLinks.length}',
                  Icons.link_rounded,
                  Colors.blueGrey
                ),
                (
                  'أقسام الأحاديث',
                  '$hadithCategoryCount',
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
                  '$azkarCategoryCount',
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
                              : AppColors.border,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(it.$3, color: it.$4, size: 23),
                          const SizedBox(height: 8),
                          Text(
                            it.$2,
                            style: AppText.amiri(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: p.text,
                            ),
                          ),
                          Text(
                            it.$1,
                            style:
                                AppText.amiri(fontSize: 13, color: p.muted),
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
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  '${r.name} · ${r.permissions.length} صلاحية · $count مستخدم',
                  style: AppText.amiri(fontSize: 12.5, color: p.text),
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
                Icon(Icons.visibility_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'عدد صلاحيات المشاهدة الأساسية: ${Permissions.viewOnlyKeys.length} صلاحية',
                    style: AppText.amiri(fontSize: 14.5, color: p.text),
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
                  Icon(Icons.person_add_alt_1_rounded,
                      color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'التسجيل الذاتي مفعّل: أي زائر يمكنه إنشاء حساب عادي بصلاحيات مشاهدة فقط.',
                      style: AppText.amiri(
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
                style: AppText.amiri(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: p.blue,
              foregroundColor: AppColors.onPrimary,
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
                          style: AppText.amiri(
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
                                    style: AppText.amiri(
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
                              style: AppText.amiri(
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
        style: AppText.amiri(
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
            style: AppText.amiri(fontWeight: FontWeight.bold)),
        content: Text(
          'هل تريد حذف الحساب @${user.username} نهائياً؟',
          style: AppText.amiri(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: AppText.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'حذف',
              style: AppText.amiri(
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
                style: AppText.amiri(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: p.blue,
              foregroundColor: AppColors.onPrimary,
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
                                    style: AppText.amiri(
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
                              style: AppText.amiri(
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
            style: AppText.amiri(fontWeight: FontWeight.bold)),
        content: Text(
          'سيتم حذف دور "${role.name}" ونقل أي مستخدمين عليه إلى دور "مستخدم عادي".',
          style: AppText.amiri(fontSize: 15, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: AppText.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'حذف',
              style: AppText.amiri(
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
      'الأذكار المضافة',
      'الكتب',
      'المحاضرات',
      'البودكاست',
      'الإذاعات',
      'القصص',
      'الفيديوهات',
      'روابط التواصل',
      'تصنيفات الأحاديث',
      'مكتبة الأحاديث',
      'تصنيفات الأذكار',
      'مكتبة الأذكار',
      'الأدعية',
      'أسماء الله الحسنى',
      'المحاسبة',
      'الزكاة والصدقات',
      'المدن والمواقيت',
      'القراء',
      'القراءات',
      'كتب التفسير',
      'خطط الختمة',
    ];
    const collections = <String?>[
      null,
      null,
      null,
      'books',
      'lectures',
      'podcasts',
      'radio',
      'stories',
      'videos',
      'contactLinks',
      'hadithCategories',
      'hadithLibrary',
      'azkarCategories',
      'azkarLibrary',
      'duas',
      'asmaAllah',
      'muhasaba',
      'zakat',
      'cities',
      'reciters',
      'qiraat',
      'tafsirBooks',
      'khatamPlans',
    ];
    if (_contentSection < 0 || _contentSection >= labels.length) {
      _contentSection = 0;
    }
    int countFor(int index) {
      final collection = collections[index];
      if (collection == null) {
        return index == 0
            ? content.announcements.length
            : index == 1
                ? content.hadiths.length
                : content.azkar.length;
      }
      return content.itemsFor(collection).length;
    }

    const addLabels = [
      'إضافة إعلان / تذكير',
      'إضافة حديث',
      'إضافة ذكر',
      'إضافة كتاب',
      'إضافة محاضرة',
      'إضافة بودكاست',
      'إضافة إذاعة',
      'إضافة قصة',
      'إضافة فيديو',
      'إضافة رابط تواصل',
      'إضافة تصنيف أحاديث',
      'إضافة حديث للمكتبة',
      'إضافة تصنيف أذكار',
      'إضافة ذكر للمكتبة',
      'إضافة دعاء',
      'إضافة اسم من أسماء الله',
      'إضافة سؤال محاسبة',
      'إضافة محتوى زكاة/صدقة',
      'إضافة مدينة',
      'إضافة قارئ',
      'إضافة قراءة',
      'إضافة كتاب تفسير',
      'إضافة خطة ختمة',
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionHeader(
          context: context,
          p: p,
          title: 'إدارة المحتوى',
          subtitle:
              'تحكم كامل في كل بيانات التطبيق: الإعلانات والأحاديث والأذكار والأدعية وأسماء الله والمحاسبة والزكاة والكتب والمحاضرات والبودكاست والإذاعات والقصص والفيديوهات والقراء والتفسير والمدن وخطط الختمة. أضف أو عدّل أو احذف المحتوى، وتظهر التغييرات فوراً لكل الأجهزة (وتعمل بدون إنترنت).',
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
                              : AppColors.border),
                    ),
                  ),
                  child: Text(
                    '${labels[i]} (${countFor(i)})',
                    style: AppText.amiri(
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
              onPressed: () {
                final collection = collections[_contentSection];
                if (collection == null) {
                  _openContentDialog(context);
                } else {
                  _openLibraryDialog(context, collection);
                }
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                addLabels[_contentSection],
                style: AppText.amiri(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.blue,
                foregroundColor: AppColors.onPrimary,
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
        else if (_contentSection == 2)
          ..._buildCustomZikrList(context, content, p)
        else
          ..._buildLibraryList(
            context,
            content,
            p,
            collections[_contentSection]!,
            labels[_contentSection],
          ),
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
              style: AppText.amiri(fontSize: 14, color: p.muted),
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
                      style: AppText.amiri(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      a['body'] ?? '',
                      style: AppText.amiri(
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
                    icon: Icon(Icons.edit_outlined,
                        color: AppColors.primary),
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
              style: AppText.amiri(fontSize: 14, color: p.muted),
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
              Icon(Icons.menu_book_rounded, color: AppColors.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((h['title'] ?? '').isNotEmpty)
                      Text(
                        h['title']!,
                        style: AppText.amiri(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: p.text,
                        ),
                      ),
                    Text(
                      h['text'] ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                          fontSize: 13.5, color: p.muted, height: 1.55),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${h['narrator'] ?? ''} · ${h['source'] ?? ''}',
                      style: AppText.amiri(fontSize: 12, color: p.gold),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تعديل',
                    icon: Icon(Icons.edit_outlined,
                        color: AppColors.primary),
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
              style: AppText.amiri(fontSize: 14, color: p.muted),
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
              Icon(Icons.auto_awesome, color: AppColors.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${z['text'] ?? ''} (${z['count'] ?? '1'} مرات)',
                      style: AppText.amiri(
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
                      style: AppText.amiri(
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
                    icon: Icon(Icons.edit_outlined,
                        color: AppColors.primary),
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

  IconData _libraryIcon(String collection) {
    switch (collection) {
      case 'books':
        return Icons.auto_stories_rounded;
      case 'lectures':
        return Icons.school_rounded;
      case 'podcasts':
        return Icons.podcasts_rounded;
      case 'radio':
        return Icons.radio_rounded;
      case 'stories':
        return Icons.auto_stories;
      case 'videos':
        return Icons.ondemand_video_rounded;
      case 'contactLinks':
        return Icons.link_rounded;
      case 'hadithCategories':
        return Icons.category_rounded;
      case 'hadithLibrary':
        return Icons.menu_book_rounded;
      case 'azkarCategories':
        return Icons.label_rounded;
      case 'azkarLibrary':
        return Icons.spa_rounded;
      case 'duas':
        return Icons.volunteer_activism_rounded;
      case 'asmaAllah':
        return Icons.auto_awesome_rounded;
      case 'muhasaba':
        return Icons.psychology_alt_rounded;
      case 'zakat':
        return Icons.savings_rounded;
      case 'cities':
        return Icons.location_city_rounded;
      case 'reciters':
        return Icons.record_voice_over_rounded;
      case 'qiraat':
        return Icons.library_music_rounded;
      case 'tafsirBooks':
        return Icons.menu_book_rounded;
      case 'khatamPlans':
        return Icons.event_note_rounded;
      default:
        return Icons.library_books_rounded;
    }
  }

  String _libraryTitle(String collection, Map<String, String> item) {
    if (collection == 'radio') return item['name'] ?? '';
    if (collection == 'reciters') return item['name'] ?? '';
    if (collection == 'cities') return item['name'] ?? '';
    if (collection == 'qiraat') return item['name'] ?? '';
    if (collection == 'asmaAllah') {
      return '${item['number'] ?? ''} - ${item['name'] ?? ''}';
    }
    if (collection == 'muhasaba') return item['question'] ?? '';
    if (collection == 'hadithLibrary') return item['category'] ?? '';
    if (collection == 'azkarLibrary') return item['category'] ?? '';
    return item['title'] ?? item['name'] ?? item['text'] ?? '';
  }

  String _librarySubtitle(String collection, Map<String, String> item) {
    switch (collection) {
      case 'books':
        return '${item['author'] ?? ''} · ${item['category'] ?? ''} · ${item['pages'] ?? '0'} صفحة';
      case 'lectures':
      case 'podcasts':
        return '${item['speaker'] ?? ''} · ${item['category'] ?? ''} · ${item['type'] ?? 'audio'} · ${item['mediaUrl'] ?? ''}';
      case 'radio':
        return '${item['country'] ?? ''} · ${item['city'] ?? ''} · ${item['streamUrl'] ?? ''}${(item['assetPath'] ?? '').trim().isNotEmpty ? ' · ${item['assetPath']}' : ''}';
      case 'stories':
        return '${item['category'] ?? ''} · ${item['type'] ?? 'text'}${(item['videoUrl'] ?? '').trim().isNotEmpty ? ' · ${item['videoUrl']}' : ''}';
      case 'videos':
        return '${item['category'] ?? ''} · ${item['url'] ?? ''}';
      case 'contactLinks':
        return '${item['value'] ?? ''} · ${item['url'] ?? ''}';
      case 'hadithCategories':
        return '${item['icon'] ?? ''} · ${item['color'] ?? ''}';
      case 'hadithLibrary':
        return '${item['text'] ?? ''} · ${item['source'] ?? ''}';
      case 'azkarCategories':
        return '${item['icon'] ?? ''}';
      case 'azkarLibrary':
        return '${item['text'] ?? ''} · ${item['count'] ?? '1'} مرة';
      case 'duas':
        return '${item['category'] ?? ''} · ${item['source'] ?? ''}';
      case 'asmaAllah':
        return item['meaning'] ?? '';
      case 'muhasaba':
        return '${item['category'] ?? ''} · ${item['icon'] ?? ''}';
      case 'zakat':
        return '${item['kind'] ?? ''} · ${item['subcategory'] ?? ''}';
      case 'cities':
        return '${item['country'] ?? ''} · ${item['latitude'] ?? ''}, ${item['longitude'] ?? ''}';
      case 'reciters':
        return '${item['englishName'] ?? ''} · ${item['format'] ?? ''}';
      case 'qiraat':
        return '${item['reader'] ?? ''} · ${item['description'] ?? ''}';
      case 'tafsirBooks':
        return '${item['author'] ?? ''} · ${item['description'] ?? ''}';
      case 'khatamPlans':
        return '${item['durationDays'] ?? ''} يوم · ${item['pagesPerDay'] ?? ''} صفحة/يوم';
      default:
        return '';
    }
  }

  List<Widget> _buildLibraryList(
    BuildContext context,
    ContentState content,
    _AdminPalette p,
    String collection,
    String sectionLabel,
  ) {
    final items = content.itemsFor(collection);
    if (items.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: _card(
            p,
            child: Text(
              'لا توجد عناصر في "$sectionLabel" حالياً. اضغط زر الإضافة لإضافة أول عنصر.',
              style: AppText.amiri(fontSize: 14, color: p.muted),
            ),
          ),
        ),
      ];
    }
    return items.map((item) {
      final id = item['id'] ?? '';
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: _card(
          p,
          margin: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Icon(_libraryIcon(collection), color: p.gold, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _libraryTitle(collection, item),
                      style: AppText.amiri(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: p.text,
                      ),
                    ),
                    if ((item['description'] ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item['description']!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.amiri(
                            fontSize: 13, color: p.muted, height: 1.5),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      _librarySubtitle(collection, item),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      style: AppText.amiri(fontSize: 11.5, color: p.gold),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تعديل',
                    icon: Icon(Icons.edit_outlined,
                        color: AppColors.primary),
                    onPressed: () => _openLibraryDialog(
                      context,
                      collection,
                      existing: item,
                    ),
                  ),
                  IconButton(
                    tooltip: 'حذف',
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.redAccent),
                    onPressed: () => _deleteContent(context, () async {
                      await ref
                          .read(contentProvider.notifier)
                          .deleteItem(collection, id);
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

  Future<String?> _saveLibraryItem(
    BuildContext context,
    String collection,
    Map<String, String>? existing,
    Map<String, String> data,
  ) async {
    final next = <String, String>{...?existing};
    next.addAll(data);
    if ((next['category'] ?? '').trim().isEmpty &&
        (collection == 'books' ||
            collection == 'lectures' ||
            collection == 'podcasts' ||
            collection == 'videos')) {
      next['category'] = 'عام';
    }
    if (collection == 'radio') {
      final stream = (next['streamUrl'] ?? '').trim();
      final asset = (next['assetPath'] ?? '').trim();
      if (stream.isEmpty && asset.isEmpty) {
        return 'أدخل رابط البث المباشر أو مسار ملف داخلي';
      }
      if ((next['country'] ?? '').trim().isEmpty) next['country'] = 'عالمية';
      if ((next['flagEmoji'] ?? '').trim().isEmpty) {
        next['flagEmoji'] = '📻';
      }
      final liveValue = (next['isLive'] ?? 'true').trim().toLowerCase();
      next['isLive'] =
          (liveValue == 'false' || liveValue == '0' || liveValue == 'لا')
              ? 'false'
              : 'true';
    }
    if (collection == 'lectures' || collection == 'podcasts') {
      final type = (next['type'] ?? '').trim().toLowerCase();
      next['type'] = (type == 'video' || type == 'فيديو')
          ? 'video'
          : (type == 'link' || type == 'رابط')
              ? 'link'
              : 'audio';
    }
    if (collection == 'stories') {
      final type = (next['type'] ?? '').trim().toLowerCase();
      next['type'] = (type == 'video' || type == 'فيديو')
          ? 'video'
          : (type == 'both' || type == 'كلاهما')
              ? 'both'
              : 'text';
    }
    await ref.read(contentProvider.notifier).saveItem(collection, next);
    return null;
  }

  Future<void> _openLibraryDialog(
    BuildContext context,
    String collection, {
    Map<String, String>? existing,
  }) async {
    final isEdit = existing != null;
    final List<_FieldSpec> fields;
    final String itemName;
    switch (collection) {
      case 'books':
        itemName = 'كتاب';
        fields = const [
          _FieldSpec(key: 'title', label: 'عنوان الكتاب', required: true),
          _FieldSpec(key: 'author', label: 'المؤلف'),
          _FieldSpec(key: 'description', label: 'الوصف', maxLines: 3),
          _FieldSpec(
            key: 'category',
            label: 'التصنيف',
            hint: 'tafsir / aqeedah / faith / qiyamah / children / hadith / general',
          ),
          _FieldSpec(
              key: 'pages',
              label: 'عدد الصفحات',
              hint: '0',
              keyboardType: TextInputType.number),
          _FieldSpec(key: 'coverImageUrl', label: 'رابط صورة الغلاف'),
          _FieldSpec(key: 'pdfUrl', label: 'رابط القراءة / PDF'),
          _FieldSpec(key: 'downloadUrl', label: 'رابط التحميل'),
        ];
        break;
      case 'lectures':
      case 'podcasts':
        itemName = collection == 'lectures' ? 'محاضرة' : 'حلقة بودكاست';
        fields = const [
          _FieldSpec(key: 'title', label: 'العنوان', required: true),
          _FieldSpec(key: 'speaker', label: 'المتحدث / الشيخ'),
          _FieldSpec(key: 'description', label: 'الوصف', maxLines: 3),
          _FieldSpec(
              key: 'category', label: 'التصنيف', hint: 'تلاوات / دروس'),
          _FieldSpec(key: 'duration', label: 'المدة', hint: '05:00'),
          _FieldSpec(
            key: 'type',
            label: 'النوع',
            hint: 'audio / video / link',
          ),
          _FieldSpec(
            key: 'mediaUrl',
            label: 'رابط الصوت/الفيديو أو المسار الداخلي',
            hint: 'https://... أو audio/surahs/1.mp3',
            required: true,
          ),
          _FieldSpec(key: 'imageUrl', label: 'رابط الصورة (اختياري)'),
        ];
        break;
      case 'radio':
        itemName = 'إذاعة';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم الإذاعة', required: true),
          _FieldSpec(key: 'country', label: 'الدولة', hint: 'مصر'),
          _FieldSpec(key: 'city', label: 'المدينة'),
          _FieldSpec(key: 'mosque', label: 'المسجد / الجهة'),
          _FieldSpec(
            key: 'streamUrl',
            label: 'رابط البث المباشر',
            hint: 'https://...',
          ),
          _FieldSpec(key: 'flagEmoji', label: 'رمز الدولة', hint: '📻'),
          _FieldSpec(key: 'isLive', label: 'بث مباشر؟', hint: 'true / false'),
          _FieldSpec(key: 'alternativeUrl', label: 'رابط بديل (اختياري)'),
          _FieldSpec(
            key: 'assetPath',
            label: 'مسار ملف داخلي (اختياري)',
            hint: 'audio/surahs/1.mp3',
          ),
        ];
        break;
      case 'stories':
        itemName = 'قصة';
        fields = const [
          _FieldSpec(key: 'title', label: 'عنوان القصة', required: true),
          _FieldSpec(
              key: 'description', label: 'الوصف', maxLines: 3, required: true),
          _FieldSpec(
            key: 'category',
            label: 'التصنيف',
            hint: 'prophets / companions / heroes / battles / conquests / states / children / general',
          ),
          _FieldSpec(
              key: 'type', label: 'النوع', hint: 'text / video / both'),
          _FieldSpec(key: 'duration', label: 'المدة', hint: '10 دقائق'),
          _FieldSpec(key: 'videoUrl', label: 'رابط الفيديو (يوتيوب أو غيره)'),
          _FieldSpec(key: 'thumbnailUrl', label: 'رابط الصورة المصغرة'),
          _FieldSpec(key: 'tags', label: 'الوسوم (مفصولة بفاصلة)'),
          _FieldSpec(key: 'heroName', label: 'اسم البطل/الصحابي (اختياري)'),
          _FieldSpec(
              key: 'textContent', label: 'نص إضافي للقصة (اختياري)', maxLines: 4),
        ];
        break;
      case 'videos':
        itemName = 'فيديو';
        fields = const [
          _FieldSpec(key: 'title', label: 'عنوان الفيديو', required: true),
          _FieldSpec(key: 'description', label: 'الوصف', maxLines: 3),
          _FieldSpec(
            key: 'url',
            label: 'رابط الفيديو',
            hint: 'https://youtube.com/...',
            required: true,
          ),
          _FieldSpec(key: 'category', label: 'التصنيف', hint: 'عام'),
          _FieldSpec(key: 'duration', label: 'المدة', hint: '05:00'),
          _FieldSpec(key: 'speaker', label: 'المتحدث (اختياري)'),
          _FieldSpec(key: 'thumbnailUrl', label: 'رابط الصورة المصغرة'),
        ];
        break;
      case 'hadithCategories':
        itemName = 'تصنيف أحاديث';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم التصنيف', required: true),
          _FieldSpec(key: 'icon', label: 'الأيقونة (رمز تعبيري)', hint: '📖'),
          _FieldSpec(
              key: 'color',
              label: 'اللون',
              hint: '0xFF1565A8',
              required: false),
        ];
        break;
      case 'hadithLibrary':
        itemName = 'حديث';
        fields = const [
          _FieldSpec(key: 'category', label: 'التصنيف', required: true),
          _FieldSpec(
              key: 'number',
              label: 'الرقم',
              keyboardType: TextInputType.number),
          _FieldSpec(key: 'title', label: 'العنوان (اختياري)'),
          _FieldSpec(
              key: 'text', label: 'نص الحديث', maxLines: 4, required: true),
          _FieldSpec(key: 'narrator', label: 'الراوي'),
          _FieldSpec(key: 'source', label: 'المصدر', hint: 'متفق عليه'),
        ];
        break;
      case 'azkarCategories':
        itemName = 'تصنيف أذكار';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم التصنيف', required: true),
          _FieldSpec(key: 'icon', label: 'الأيقونة (رمز تعبيري)', hint: '📿'),
        ];
        break;
      case 'azkarLibrary':
        itemName = 'ذكر';
        fields = const [
          _FieldSpec(key: 'category', label: 'التصنيف', required: true),
          _FieldSpec(key: 'text', label: 'العنوان', required: true),
          _FieldSpec(
              key: 'arabic', label: 'النص العربي', maxLines: 4, required: true),
          _FieldSpec(
              key: 'count',
              label: 'عدد المرات',
              hint: '1',
              keyboardType: TextInputType.number),
          _FieldSpec(key: 'virtue', label: 'الفضل', maxLines: 2),
        ];
        break;
      case 'duas':
        itemName = 'دعاء';
        fields = const [
          _FieldSpec(key: 'title', label: 'العنوان', required: true),
          _FieldSpec(
              key: 'text', label: 'نص الدعاء', maxLines: 4, required: true),
          _FieldSpec(
              key: 'category',
              label: 'التصنيف',
              hint: 'أدعية يومية',
              required: true),
          _FieldSpec(key: 'virtue', label: 'الفضل'),
          _FieldSpec(key: 'source', label: 'المصدر'),
          _FieldSpec(key: 'icon', label: 'الأيقونة', hint: '🤲'),
          _FieldSpec(key: 'prophetName', label: 'اسم النبي (اختياري)'),
        ];
        break;
      case 'asmaAllah':
        itemName = 'اسم من أسماء الله';
        fields = const [
          _FieldSpec(
              key: 'number',
              label: 'الرقم',
              keyboardType: TextInputType.number),
          _FieldSpec(key: 'name', label: 'الاسم', required: true),
          _FieldSpec(
              key: 'meaning', label: 'المعنى', maxLines: 3, required: true),
        ];
        break;
      case 'muhasaba':
        itemName = 'سؤال محاسبة';
        fields = const [
          _FieldSpec(key: 'category', label: 'التصنيف', required: true),
          _FieldSpec(
              key: 'question',
              label: 'السؤال',
              maxLines: 3,
              required: true),
          _FieldSpec(key: 'icon', label: 'الأيقونة', hint: '🌙'),
          _FieldSpec(key: 'color', label: 'اللون', hint: '0xFF4CAF50'),
        ];
        break;
      case 'zakat':
        itemName = 'محتوى زكاة/صدقة';
        fields = const [
          _FieldSpec(
              key: 'kind',
              label: 'النوع',
              hint: 'zakat / sadaqah / difference',
              required: true),
          _FieldSpec(key: 'title', label: 'العنوان', required: true),
          _FieldSpec(
              key: 'content', label: 'المحتوى', maxLines: 5, required: true),
          _FieldSpec(key: 'icon', label: 'الأيقونة', hint: '💰'),
          _FieldSpec(key: 'subcategory', label: 'التصنيف الفرعي'),
        ];
        break;
      case 'cities':
        itemName = 'مدينة';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم المدينة', required: true),
          _FieldSpec(key: 'country', label: 'الدولة'),
          _FieldSpec(
              key: 'latitude',
              label: 'خط العرض',
              hint: '24.7136',
              keyboardType: TextInputType.number),
          _FieldSpec(
              key: 'longitude',
              label: 'خط الطول',
              hint: '46.6753',
              keyboardType: TextInputType.number),
        ];
        break;
      case 'reciters':
        itemName = 'قارئ';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم القارئ', required: true),
          _FieldSpec(key: 'englishName', label: 'الاسم بالإنجليزية'),
          _FieldSpec(key: 'format', label: 'الصيغة', hint: 'mp3_128'),
          _FieldSpec(key: 'audioUrl', label: 'رابط الصوت (اختياري)'),
        ];
        break;
      case 'qiraat':
        itemName = 'قراءة';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم القراءة', required: true),
          _FieldSpec(key: 'reader', label: 'القارئ / الراوي'),
          _FieldSpec(
              key: 'description', label: 'الوصف', maxLines: 3),
        ];
        break;
      case 'tafsirBooks':
        itemName = 'كتاب تفسير';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم التفسير', required: true),
          _FieldSpec(key: 'author', label: 'المؤلف'),
          _FieldSpec(
              key: 'description', label: 'الوصف', maxLines: 3),
          _FieldSpec(key: 'apiEndpoint', label: 'المعرف/الرابط (اختياري)'),
        ];
        break;
      case 'khatamPlans':
        itemName = 'خطة ختمة';
        fields = const [
          _FieldSpec(key: 'name', label: 'اسم الخطة', required: true),
          _FieldSpec(
              key: 'durationDays',
              label: 'عدد الأيام',
              hint: '30',
              keyboardType: TextInputType.number,
              required: true),
          _FieldSpec(
              key: 'pagesPerDay',
              label: 'صفحات يومياً',
              hint: '20',
              keyboardType: TextInputType.number,
              required: true),
          _FieldSpec(key: 'description', label: 'الوصف', maxLines: 2),
        ];
        break;
      case 'contactLinks':
      default:
        itemName = 'رابط تواصل';
        fields = const [
          _FieldSpec(key: 'title', label: 'العنوان', required: true),
          _FieldSpec(key: 'subtitle', label: 'وصف مختصر'),
          _FieldSpec(key: 'value', label: 'القيمة المعروضة'),
          _FieldSpec(
              key: 'url', label: 'الرابط', hint: 'https://...', required: true),
          _FieldSpec(key: 'copyValue', label: 'قيمة النسخ (اختياري)'),
        ];
        break;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _FieldsFormDialog(
        title: isEdit ? 'تعديل $itemName' : 'إضافة $itemName',
        submitLabel: isEdit ? 'حفظ التعديل' : 'إضافة',
        fields: fields,
        initialValues: existing,
        onSubmit: (data) =>
            _saveLibraryItem(context, collection, existing, data),
        onDone: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (result == true && context.mounted) {
      _toast(context, isEdit ? 'تم حفظ التعديلات' : 'تمت الإضافة بنجاح');
    }
  }

  Future<void> _deleteContent(
      BuildContext context, Future<void> Function() action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text('حذف العنصر',
            style: AppText.amiri(fontWeight: FontWeight.bold)),
        content: Text('هل تريد حذف هذا العنصر من المحتوى؟',
            style: AppText.amiri(fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: AppText.amiri()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'حذف',
              style: AppText.amiri(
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
            onPressed: ui.hiddenRoutes.isEmpty &&
                    ui.iconOverrides.isEmpty &&
                    !ui.hasAppearanceOverride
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
                style: AppText.amiri(fontWeight: FontWeight.bold)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _buildGlobalAppearanceCard(context, p, ui),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: _card(
            p,
            child: Row(
              children: [
                Icon(Icons.public_rounded, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'المخفية عامّياً: ${ui.hiddenRoutes.length} · الأيقونات المخصصة: ${ui.iconOverrides.length}'
                    '${ui.hasAppearanceOverride ? ' · مظهر عام مخصص' : ''}',
                    style: AppText.amiri(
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
                          style: AppText.amiri(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: p.text,
                          ),
                        ),
                        Text(
                          '${feature.route}${overridden ? ' · أيقونة مخصصة' : ''}',
                          textDirection: TextDirection.ltr,
                          style: AppText.amiri(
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

  Future<void> _updateGlobalAppearance({
    Object? themeMode = _adminUnset,
    Object? paletteIndex = _adminUnset,
    Object? accentIndex = _adminUnset,
    Object? fontFamily = _adminUnset,
    Object? fontScale = _adminUnset,
    Object? cornerStyle = _adminUnset,
    Object? reducedMotion = _adminUnset,
    Object? iconFrameIndex = _adminUnset,
    bool? forceAppearance,
    Object? primaryColor = _adminUnset,
    Object? accentColor = _adminUnset,
    Object? backgroundColor = _adminUnset,
    Object? surfaceColor = _adminUnset,
    Object? fieldColor = _adminUnset,
    Object? textColor = _adminUnset,
    Object? headingFontFamily = _adminUnset,
    Object? inputStyle = _adminUnset,
    Object? backgroundStyle = _adminUnset,
    BuildContext? context,
  }) async {
    try {
      await ref.read(globalUiConfigProvider.notifier).updateAppearance(
            themeMode: themeMode,
            paletteIndex: paletteIndex,
            accentIndex: accentIndex,
            fontFamily: fontFamily,
            fontScale: fontScale,
            cornerStyle: cornerStyle,
            reducedMotion: reducedMotion,
            iconFrameIndex: iconFrameIndex,
            forceAppearance: forceAppearance,
            primaryColor: primaryColor,
            accentColor: accentColor,
            backgroundColor: backgroundColor,
            surfaceColor: surfaceColor,
            fieldColor: fieldColor,
            textColor: textColor,
            headingFontFamily: headingFontFamily,
            inputStyle: inputStyle,
            backgroundStyle: backgroundStyle,
          );
      if (context != null && context.mounted) {
        _toast(context, 'تم حفظ المظهر العام وسيُزامن لكل الأجهزة المتصلة');
      }
    } on AuthException catch (e) {
      if (context != null && context.mounted) {
        _toast(context, e.message, error: true);
      }
    }
  }

  Widget _appearanceChip({
    required bool selected,
    required String label,
    required VoidCallback onTap,
    required Color accent,
    required Color text,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: selected ? 0.2 : 0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : accent.withValues(alpha: 0.25),
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppText.amiri(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: text,
          ),
        ),
      ),
    );
  }

  Widget _buildGlobalAppearanceCard(
    BuildContext context,
    _AdminPalette p,
    GlobalUiConfig ui,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _card(
        p,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: p.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'المظهر العام لجميع الأجهزة',
                    style: AppText.amiri(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: p.text,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'اختر الألوان والخط والحجم وشكل الحواف لتطبيقها على كل الأجهزة المتصلة (فون/كمبيوتر/ويب). أي خيار "افتراضي" يترك حرية التخصيص للمستخدم.',
              style: AppText.amiri(fontSize: 12, color: p.muted, height: 1.5),
            ),
            const SizedBox(height: 12),
            LiveAppearancePreview(
              effective: EffectiveAppearance.resolve(
                const UserUiPrefs(),
                ui,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: p.gold,
              title: Text(
                'إجبار جميع الأجهزة على المظهر العام',
                style: AppText.amiri(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: p.text,
                ),
              ),
              subtitle: Text(
                'إن كان مفعّلاً يتجاوز المظهر العام أي تخصيص محلي لكل المستخدمين.',
                style: AppText.amiri(fontSize: 11.5, color: p.muted),
              ),
              value: ui.forceAppearance,
              onChanged: (v) => _updateGlobalAppearance(
                forceAppearance: v,
                context: context,
              ),
            ),
            const Divider(height: 18),
            Text('نمط الألوان',
                style: AppText.amiri(
                    fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 7, runSpacing: 7, children: [
              _appearanceChip(
                selected: ui.themeMode == null,
                label: 'افتراضي',
                accent: p.blue,
                text: p.text,
                onTap: () => _updateGlobalAppearance(
                    themeMode: null, context: context),
              ),
              ...kThemeModeOptions.map((mode) => _appearanceChip(
                    selected: ui.themeMode == mode,
                    label: themeModeLabel(mode),
                    accent: p.blue,
                    text: p.text,
                    onTap: () => _updateGlobalAppearance(
                        themeMode: mode, context: context),
                  )),
            ]),
            const SizedBox(height: 12),
            Text('لوحة الألوان الكاملة',
                style: AppText.amiri(
                    fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 7, runSpacing: 7, children: [
              _appearanceChip(
                selected: ui.paletteIndex == null,
                label: 'افتراضي',
                accent: p.gold,
                text: p.text,
                onTap: () => _updateGlobalAppearance(
                    paletteIndex: null, context: context),
              ),
              ...List.generate(
                kColorPaletteOptions.length,
                (i) => _appearanceChip(
                  selected: ui.paletteIndex == i,
                  label: kColorPaletteOptions[i].label,
                  accent: kColorPaletteOptions[i].primary,
                  text: p.text,
                  onTap: () => _updateGlobalAppearance(
                      paletteIndex: i, context: context),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Text('لون التمييز',
                style: AppText.amiri(
                    fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 7, runSpacing: 7, children: [
              _appearanceChip(
                selected: ui.accentIndex == null,
                label: 'افتراضي',
                accent: p.gold,
                text: p.text,
                onTap: () => _updateGlobalAppearance(
                    accentIndex: null, context: context),
              ),
              ...List.generate(
                kAccentOptions.length,
                (i) => _appearanceChip(
                  selected: ui.accentIndex == i,
                  label: kAccentOptions[i].label,
                  accent: kAccentOptions[i].color,
                  text: p.text,
                  onTap: () => _updateGlobalAppearance(
                      accentIndex: i, context: context),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Text('الخط',
                style: AppText.amiri(
                    fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 7, runSpacing: 7, children: [
              _appearanceChip(
                selected: ui.fontFamily == null,
                label: 'افتراضي',
                accent: p.gold,
                text: p.text,
                onTap: () => _updateGlobalAppearance(
                    fontFamily: null, context: context),
              ),
              ...kFontFamilyOptions.map((f) => _appearanceChip(
                    selected: ui.fontFamily == f.id,
                    label: f.label,
                    accent: p.gold,
                    text: p.text,
                    onTap: () => _updateGlobalAppearance(
                        fontFamily: f.id, context: context),
                  )),
            ]),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text('حجم الخط',
                      style: AppText.amiri(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: p.text)),
                ),
                if (ui.fontScale != null)
                  TextButton(
                    onPressed: () => _updateGlobalAppearance(
                        fontScale: null, context: context),
                    child: Text('افتراضي',
                        style: AppText.amiri(fontSize: 12, color: p.muted)),
                  ),
              ],
            ),
            Slider(
              value: (ui.fontScale ?? 1.0).clamp(0.85, 1.45),
              min: 0.85,
              max: 1.45,
              divisions: 12,
              activeColor: p.gold,
              label: '${((ui.fontScale ?? 1.0) * 100).round()}%',
              onChanged: (v) => _updateGlobalAppearance(
                  fontScale: v, context: context),
            ),
            Text('شكل الحواف والأزرار',
                style: AppText.amiri(
                    fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 7, runSpacing: 7, children: [
              _appearanceChip(
                selected: ui.cornerStyle == null,
                label: 'افتراضي',
                accent: p.blue,
                text: p.text,
                onTap: () => _updateGlobalAppearance(
                    cornerStyle: null, context: context),
              ),
              ...kCornerStyleOptions.map((c) => _appearanceChip(
                    selected: ui.cornerStyle == c.id,
                    label: c.label,
                    accent: p.blue,
                    text: p.text,
                    onTap: () => _updateGlobalAppearance(
                        cornerStyle: c.id, context: context),
                  )),
            ]),
            const SizedBox(height: 12),
            Text('إطار الأيقونات',
                style: AppText.amiri(
                    fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 7, runSpacing: 7, children: [
              _appearanceChip(
                selected: ui.iconFrameIndex == null,
                label: 'افتراضي',
                accent: p.gold,
                text: p.text,
                onTap: () => _updateGlobalAppearance(
                    iconFrameIndex: null, context: context),
              ),
              ...List.generate(
                kIconFrameOptions.length,
                (i) => _appearanceChip(
                  selected: ui.iconFrameIndex == i,
                  label: iconFrameLabel(kIconFrameOptions[i]),
                  accent: p.gold,
                  text: p.text,
                  onTap: () => _updateGlobalAppearance(
                      iconFrameIndex: i, context: context),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Builder(builder: (context) {
              final base = SiraajPalette.resolve(
                isDark: (ui.themeMode == 'dark') ||
                    (ui.themeMode == 'system' &&
                        Theme.of(context).brightness == Brightness.dark),
                primarySeed: kColorPaletteOptions[ui.paletteIndex ?? 0].primary,
                accentSeed: kAccentOptions[ui.accentIndex ?? 0].color,
              );
              return AppearanceExtraControls(
                primaryColor: ui.primaryColor,
                accentColor: ui.accentColor,
                backgroundColor: ui.backgroundColor,
                surfaceColor: ui.surfaceColor,
                fieldColor: ui.fieldColor,
                textColor: ui.textColor,
                headingFontFamily: ui.headingFontFamily,
                inputStyle: ui.inputStyle ?? 'filled',
                backgroundStyle: ui.backgroundStyle ?? 'solid',
                fallbackPrimary:
                    kColorPaletteOptions[ui.paletteIndex ?? 0].primary,
                fallbackAccent: kAccentOptions[ui.accentIndex ?? 0].color,
                fallbackBackground: base.background,
                fallbackSurface: base.surface,
                fallbackField: base.surfaceAlt,
                fallbackText: base.text,
                text: p.text,
                muted: p.muted,
                border: p.isDark
                    ? Colors.white.withValues(alpha: 0.10)
                    : AppColors.border,
                accent: p.gold,
                onPrimaryColorChanged: (v) =>
                    _updateGlobalAppearance(primaryColor: v, context: context),
                onAccentColorChanged: (v) =>
                    _updateGlobalAppearance(accentColor: v, context: context),
                onBackgroundColorChanged: (v) => _updateGlobalAppearance(
                    backgroundColor: v, context: context),
                onSurfaceColorChanged: (v) =>
                    _updateGlobalAppearance(surfaceColor: v, context: context),
                onFieldColorChanged: (v) =>
                    _updateGlobalAppearance(fieldColor: v, context: context),
                onTextColorChanged: (v) =>
                    _updateGlobalAppearance(textColor: v, context: context),
                onHeadingFontChanged: (v) => _updateGlobalAppearance(
                    headingFontFamily: v, context: context),
                onInputStyleChanged: (v) =>
                    _updateGlobalAppearance(inputStyle: v, context: context),
                onBackgroundStyleChanged: (v) => _updateGlobalAppearance(
                    backgroundStyle: v, context: context),
              );
            }),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: p.gold,
              title: Text(
                'تقليل الحركة والانتقالات',
                style: AppText.amiri(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: p.text,
                ),
              ),
              value: ui.reducedMotion ?? false,
              onChanged: (v) => _updateGlobalAppearance(
                  reducedMotion: v, context: context),
            ),
          ],
        ),
      ),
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
                      style: AppText.amiri(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'اختر أيقونة تظهر لجميع المستخدمين على كل الأجهزة.',
                      style: AppText.amiri(fontSize: 12.5, color: p.muted),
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
                                          : AppColors.border),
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
                                    style: AppText.amiri(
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
                              style: AppText.amiri(
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, ''),
                          child: Text('استعادة الافتراضية',
                              style: AppText.amiri(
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
                style: AppText.amiri(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: p.text,
                ),
              ),
              subtitle: Text(
                allowSignup
                    ? 'مفعّل: أي حساب جديد يحصل على دور "مستخدم عادي" صلاحيات مشاهدة فقط.'
                    : 'متوقف: لا يمكن للزوار إنشاء حسابات جديدة حالياً.',
                style: AppText.amiri(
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
                  style: AppText.amiri(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'غيّر كلمة مرور حساب المشرف أو بياناته من تبويب المستخدمون (زر التعديل بجانب حسابك). '
                  'كلمة المرور الافتراضية لأول تشغيل: admin / admin123.',
                  style: AppText.amiri(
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
                    style: AppText.amiri(fontWeight: FontWeight.bold),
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
                Icon(Icons.info_outline, color: AppColors.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'البيانات (الحسابات، الأدوار، المحتوى المضاف) محفوظة محلياً على الجهاز. '
                    'لنوع الحساب: مشرف عام (كل الصلاحيات) ومستخدم عادي (مشاهدة فقط) وأدوار مخصصة تضيفها أنت.',
                    style: AppText.amiri(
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
        style: AppText.amiri(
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
                    style: AppText.amiri(
                        color: Colors.redAccent, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                ],
                for (final f in widget.fields) ...[
                  TextFormField(
                    controller: _controllers[f.key],
                    maxLines: f.maxLines,
                    keyboardType: f.keyboardType,
                    style: AppText.amiri(fontSize: 15, color: p.text),
                    decoration: InputDecoration(
                      labelText: f.label,
                      hintText: f.hint,
                      labelStyle: AppText.amiri(fontSize: 14),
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
          child: Text('إلغاء', style: AppText.amiri()),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: p.blue,
            foregroundColor: AppColors.onPrimary,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
          child: Text(
            _saving ? 'جارٍ الحفظ...' : widget.submitLabel,
            style: AppText.amiri(fontWeight: FontWeight.bold),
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
        style: AppText.amiri(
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
                    style: AppText.amiri(
                        color: Colors.redAccent, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                ],
                if (!_isEdit) ...[
                  TextFormField(
                    controller: _username,
                    enabled: !_saving,
                    style: AppText.amiri(fontSize: 15, color: p.text),
                    decoration: InputDecoration(
                      labelText: 'اسم المستخدم',
                      labelStyle: AppText.amiri(fontSize: 14),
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
                  style: AppText.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'الاسم المعروض',
                    labelStyle: AppText.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _email,
                  enabled: !_saving,
                  keyboardType: TextInputType.emailAddress,
                  style: AppText.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني (اختياري)',
                    labelStyle: AppText.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _roleId,
                  isExpanded: true,
                  style: AppText.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'الدور',
                    labelStyle: AppText.amiri(fontSize: 14),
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
                  style: AppText.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: _isEdit
                        ? 'كلمة مرور جديدة (اتركها فارغة لعدم التغيير)'
                        : 'كلمة المرور',
                    labelStyle: AppText.amiri(fontSize: 14),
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
                      style: AppText.amiri(fontSize: 15, color: p.text),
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
          child: Text('إلغاء', style: AppText.amiri()),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: p.blue,
            foregroundColor: AppColors.onPrimary,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
          child: Text(
            _saving ? 'جارٍ الحفظ...' : 'حفظ',
            style: AppText.amiri(fontWeight: FontWeight.bold),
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
          style: AppText.amiri(fontSize: 14, color: p.text),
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
        style: AppText.amiri(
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
                    style: AppText.amiri(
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
                      style: AppText.amiri(
                          fontSize: 13, color: p.muted, height: 1.5),
                    ),
                  ),
                TextFormField(
                  controller: _name,
                  enabled: _canEditName && !_saving && !_isAdminRole,
                  style: AppText.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'اسم الدور',
                    labelStyle: AppText.amiri(fontSize: 14),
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
                  style: AppText.amiri(fontSize: 15, color: p.text),
                  decoration: InputDecoration(
                    labelText: 'وصف مختصر (اختياري)',
                    labelStyle: AppText.amiri(fontSize: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'صلاحيات الإدارة',
                  style: AppText.amiri(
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
                        style: AppText.amiri(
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
                        style: AppText.amiri(fontSize: 12.5),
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
          child: Text('إلغاء', style: AppText.amiri()),
        ),
        if (!_isAdminRole)
          ElevatedButton(
            onPressed: _saving ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: p.blue,
              foregroundColor: AppColors.onPrimary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22)),
            ),
            child: Text(
              _saving ? 'جارٍ الحفظ...' : 'حفظ الدور',
              style: AppText.amiri(fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}

const Object _adminUnset = Object();
