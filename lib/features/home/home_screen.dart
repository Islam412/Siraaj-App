import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/content/content_providers.dart';
import '../../core/l10n/app_l10n.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/responsive/responsive.dart';
import '../../core/ui/appearance_providers.dart';
import '../../core/ui/app_icon_image.dart';
import '../prayer/services/prayer_time_service.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _formatDuration(Duration duration) {
    final d = duration.isNegative ? Duration.zero : duration;
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = ref.watch(contentProvider);
    final prayer = ref.watch(prayerProvider);

    final userUi = ref.watch(userUiPrefsProvider);
    final globalUi = ref.watch(globalUiConfigProvider);
    final effective = ref.watch(effectiveAppearanceProvider);
    final features = userUi.orderedFeatures(globalUi);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.appBar : AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        titleSpacing: 10,
        centerTitle: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/icons/app_icon.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.auto_stories,
                  color: AppColors.accentLight,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سراج',
                    style: AppText.amiri(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    l.t('رفيقك اليومي إلى الخير',
                        'Your daily companion to goodness'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.amiri(
                      fontSize: 10.5,
                      color: AppColors.accentSoft,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Tooltip(
            message: l.t('التبديل إلى الإنجليزية', 'Switch to Arabic'),
            child: TextButton(
              key: const ValueKey('language_toggle'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                minimumSize: const Size(38, 36),
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              onPressed: () => ref.read(localeProvider.notifier).toggle(),
              child: Text(
                l.isEnglish ? 'ع' : 'EN',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
              size: 22,
            ),
            onPressed: () => ref.read(userUiPrefsProvider.notifier).toggleTheme(),
            tooltip: isDark
                ? l.t('الوضع النهاري', 'Light mode')
                : l.t('الوضع الليلي', 'Dark mode'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined,
                color: Colors.white, size: 22),
            tooltip: l.t('الإعدادات', 'Settings'),
            onPressed: () => _showSettings(context),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: IconButton(
              icon: Icon(
                Icons.admin_panel_settings_outlined,
                color: AppColors.accentSoft,
                size: 23,
              ),
              tooltip: l.t('لوحة التحكم (للمشرف)', 'Admin dashboard'),
              onPressed: () => context.push('/dashboard'),
            ),
          ),
        ],
      ),
      body: Container(
        color: AppColors.scaffoldColor,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final iconSize = _getIconSize(constraints.maxWidth);
            final crossAxisCount = _getCrossAxisCount(constraints.maxWidth);
            final childAspectRatio = _getChildAspectRatio(constraints.maxWidth);

            return SingleChildScrollView(
              padding: Responsive.pageInsets(context, top: 16, bottom: 30),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                      maxWidth: Responsive.wideContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPrayerBanner(context, isDark, prayer),
                      if (content.announcements.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _buildAnnouncements(context, isDark, content),
                      ],
                      const SizedBox(height: 16),
                      _buildQuickActions(context, isDark),
                      const SizedBox(height: 18),
                      _buildSectionHeader(context, isDark, features.length),
                      const SizedBox(height: 10),
                      GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: childAspectRatio,
                        children: features
                            .map(
                              (feature) => _buildFeatureCard(
                                context,
                                iconPath: userUi.iconFor(
                                  feature.route,
                                  globalUi,
                                  feature.iconAsset,
                                ),
                                title: feature.titleForLocale(l.isEnglish),
                                subtitle: feature.subtitle,
                                iconSize: iconSize,
                                iconFrame: effective.iconFrame,
                                accent: effective.accentColor,
                                onTap: () => context.push(feature.route),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    final accent = AppColors.accent;
    final l = context.l10n;
    final items = [
      (
        l.t('التذكيرات', 'Reminders'),
        Icons.notifications_active_rounded,
        '/reminders',
        accent
      ),
      (
        l.t('أوقات الصلاة', 'Prayer Times'),
        Icons.access_time_filled_rounded,
        '/prayer',
        AppColors.primary
      ),
      (
        l.t('المساعد الذكي', 'Assistant'),
        Icons.auto_awesome_rounded,
        '/assistant',
        AppColors.success
      ),
      (
        l.t('القبلة', 'Qibla'),
        Icons.explore_rounded,
        '/qibla',
        AppColors.accent
      ),
    ];
    return Row(
      children: List.generate(items.length, (i) {
        final item = items[i];
        final surface = AppColors.surface;
        return Expanded(
          child: Padding(
            padding:
                EdgeInsetsDirectional.only(end: i == items.length - 1 ? 0 : 8),
            child: Material(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push(item.$3),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(item.$2, color: item.$4, size: 22),
                      const SizedBox(height: 4),
                      Text(
                        item.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.amiri(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color:
                              AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSectionHeader(BuildContext context, bool isDark, int count) {
    final l = context.l10n;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.grid_view_rounded,
              size: 17, color: AppColors.accent),
        ),
        const SizedBox(width: 8),
        Text(
          l.t('أقسام التطبيق', 'App Sections'),
          style: AppText.amiri(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : AppColors.primary)
                .withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            l.t('$count قسماً', '$count sections'),
            style: AppText.amiri(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnnouncements(
    BuildContext context,
    bool isDark,
    ContentState content,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.campaign_rounded,
                color: AppColors.accent, size: 20),
            const SizedBox(width: 6),
            Text(
              context.l10n.t('تذكيرات وإعلانات', 'Announcements'),
              style: AppText.amiri(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...content.announcements.map((a) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a['emoji'] ?? '📣', style: const TextStyle(fontSize: 23)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a['title'] ?? '',
                        style: AppText.amiri(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color:
                              AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        a['body'] ?? '',
                        style: AppText.amiri(
                          fontSize: 13.5,
                          color:
                              AppColors.muted,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  double _getIconSize(double screenWidth) {
    if (screenWidth < 400) return 66;
    if (screenWidth < 600) return 74;
    if (screenWidth < 900) return 82;
    if (screenWidth < 1200) return 94;
    return 108;
  }

  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth < 400) return 2;
    if (screenWidth < 600) return 2;
    if (screenWidth < 900) return 3;
    if (screenWidth < 1200) return 4;
    return 5;
  }

  double _getChildAspectRatio(double screenWidth) {
    if (screenWidth < 600) return 0.85;
    if (screenWidth < 900) return 0.95;
    return 1.0;
  }

  Widget _buildPrayerBanner(
      BuildContext context, bool isDark, PrayerState prayer) {
    final l = context.l10n;
    final lang = l.isEnglish ? 'en' : 'ar';
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/app_banner.png',
              fit: BoxFit.cover,
              alignment: Alignment.bottomCenter,
              errorBuilder: (context, error, stackTrace) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      AppColors.primaryLight,
                      AppColors.primaryLight
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.38),
                    Colors.black.withValues(alpha: 0.18),
                    Colors.black.withValues(alpha: 0.58),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        color: AppColors.accentSoft, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            prayer.gregorianDateLabelFor(lang),
                            textAlign: TextAlign.center,
                            style: AppText.amiri(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            prayer.hijriDateLabelFor(lang),
                            textAlign: TextAlign.center,
                            style: AppText.amiri(
                              color: AppColors.accentSoft,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l.t('الصلاة التالية', 'Next Prayer'),
                  style: AppText.amiri(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  prayer.nextPrayerNameFor(lang),
                  style: AppText.amiri(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(30),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _formatDuration(prayer.timeRemaining),
                        style: AppText.amiri(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  prayer.nextPrayerTime != null
                      ? l.t(
                          'الساعة ${PrayerTimeService.formatTime(prayer.nextPrayerTime!, true)}',
                          'at ${PrayerTimeService.formatTime(prayer.nextPrayerTime!, true)}',
                        )
                      : (prayer.error ??
                          l.t('جارٍ تحديد الموقع...', 'Detecting location...')),
                  textAlign: TextAlign.center,
                  style: AppText.amiri(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String iconPath,
    required String title,
    required String subtitle,
    required double iconSize,
    required String iconFrame,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : AppColors.border;
    final icon = SiraajIconImage(
      iconPath,
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.auto_stories_rounded,
          color: isDark ? Colors.white54 : AppColors.primary,
          size: iconSize * 0.72,
        );
      },
    );
    Widget framedIcon;
    switch (iconFrame) {
      case 'soft':
        framedIcon = Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
            shape: BoxShape.circle,
          ),
          child: icon,
        );
      case 'rounded':
        framedIcon = Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: isDark ? 0.18 : 0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.55)),
          ),
          child: icon,
        );
      case 'glow':
        framedIcon = Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.45),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: icon,
        );
      default:
        framedIcon = icon;
    }

    return Semantics(
      button: true,
      label: title,
      child: Material(
        color: accent.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: accent.withValues(alpha: 0.16),
          highlightColor: accent.withValues(alpha: 0.08),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: iconFrame == 'none'
                    ? borderColor
                    : accent.withValues(alpha: 0.35),
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [AppColors.primaryDark, AppColors.surfaceAlt]
                    : [Colors.white, AppColors.surfaceAlt],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                framedIcon,
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.amiri(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.amiri(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    final surface = AppColors.surface;
    final text = AppColors.text;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.pageInsets(sheetContext, top: 14, bottom: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.sheetWidth(sheetContext, max: 640),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    sheetContext.l10n.t('الإعدادات', 'Settings'),
                    style: AppText.amiri(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final l = context.l10n;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.translate_rounded,
                              color: AppColors.accent),
                          title: Text(
                            l.t('اللغة / Language', 'Language / اللغة'),
                            style: AppText.amiri(fontSize: 16),
                          ),
                          subtitle: Text(
                            l.t('العربية (RTL) — اضغط للتبديل إلى الإنجليزية',
                                'English (LTR) — tap to switch to Arabic'),
                            style: AppText.amiri(fontSize: 12),
                          ),
                          trailing: FilledButton.tonal(
                            key: const ValueKey('language_toggle_sheet'),
                            onPressed: () =>
                                ref.read(localeProvider.notifier).toggle(),
                            child: Text(
                              l.isEnglish ? 'العربية' : 'English',
                              style: AppText.amiri(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.dashboard_rounded,
                              color: AppColors.primary),
                          title: Text(
                              l.t('لوحة التحكم (دخول المشرف)',
                                  'Admin dashboard (login)'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('إدارة المستخدمين والمحتوى والإعدادات',
                                  'Manage users, content and settings'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push('/dashboard');
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.notifications_active_rounded,
                              color: AppColors.accent),
                          title: Text(l.t('الأذان والتذكيرات', 'Adhan & Reminders'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('تنبيهات الصلاة والصلوات والأذكار',
                                  'Prayer, Salawat and Azkar alerts'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push('/reminders');
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.palette_rounded,
                              color: AppColors.primary),
                          title: Text(
                              l.t('تخصيص الواجهة (لكل مستخدم)',
                                  'Appearance studio (per user)'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('الثيم والألوان والخط وترتيب الأقسام',
                                  'Theme, colors, fonts and sections'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push('/appearance');
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.sync_rounded,
                              color: AppColors.success),
                          title: Text(l.t('المزامنة والحساب', 'Sync & Account'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('المزامنة بين الأجهزة وإدارة الجلسة',
                                  'Multi-device sync and session'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push('/sync');
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.my_location,
                              color: AppColors.primary),
                          title: Text(l.t('تحديث الموقع', 'Update location'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('الحصول على الموقع الحالي',
                                  'Use current device location'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            ref.read(prayerProvider.notifier).refreshLocation();
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.location_city,
                              color: AppColors.primary),
                          title: Text(l.t('اختيار مدينة', 'Choose a city'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('تحديد مدينة يدوياً', 'Set city manually'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push('/prayer');
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading:
                              Icon(Icons.auto_awesome, color: AppColors.accent),
                          title: Text(l.t('المساعد الذكي', 'Smart Assistant'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('اسأل في أساسيات الإسلام والأذكار والأدعية',
                                  'Ask about Islam, Azkar and Duas'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push('/assistant');
                          },
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.contact_support_outlined,
                              color: AppColors.accent),
                          title: Text(
                              l.t('تواصل مع المطور', 'Contact the developer'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('مهندس اسلام حمدى - معلومات التواصل والدعم',
                                  'Eng. Islam Hamdy — contact & support'),
                              style: AppText.amiri(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            context.push('/contact');
                          },
                        ),
                        const Divider(),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l.t('الوضع الليلي', 'Dark mode'),
                              style: AppText.amiri(fontSize: 16)),
                          subtitle: Text(
                              l.t('تفعيل الوضع الداكن', 'Enable dark theme'),
                              style: AppText.amiri(fontSize: 12)),
                          value:
                              Theme.of(context).brightness == Brightness.dark,
                          onChanged: (value) {
                            ref.read(userUiPrefsProvider.notifier).toggleTheme();
                          },
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      sheetContext.l10n.t(
                        'سراج · رفيقك اليومي إلى الخير · الإصدار 2.6.0',
                        'Siraaj · Your daily companion to goodness · v2.6.0',
                      ),
                      style: AppText.amiri(
                        fontSize: 11.5,
                        color: text.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
