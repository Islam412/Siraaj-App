import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/content/content_providers.dart';
import '../../core/providers/prayer_providers.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/responsive/responsive.dart';
import '../../core/ui/appearance_providers.dart';
import '../prayer/services/prayer_time_service.dart';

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
    final features = userUi.orderedFeatures(globalUi);

    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8),
        foregroundColor: Colors.white,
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
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.auto_stories,
                  color: Color(0xFFD4AC4E),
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
                    style: GoogleFonts.amiri(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'رفيقك اليومي إلى الخير',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.amiri(
                      fontSize: 10.5,
                      color: const Color(0xFFF1DBA8),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
              size: 22,
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
            tooltip: isDark ? 'الوضع النهاري' : 'الوضع الليلي',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined,
                color: Colors.white, size: 22),
            tooltip: 'الإعدادات',
            onPressed: () => _showSettings(context),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: IconButton(
              icon: const Icon(
                Icons.admin_panel_settings_outlined,
                color: Color(0xFFF1DBA8),
                size: 23,
              ),
              tooltip: 'لوحة التحكم (للمشرف)',
              onPressed: () => context.push('/dashboard'),
            ),
          ),
        ],
      ),
      body: Container(
        color: isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8),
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
                      _buildSectionHeader(isDark, features.length),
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
                                iconPath: globalUi.iconFor(
                                    feature.route, feature.iconAsset),
                                title: feature.title,
                                subtitle: feature.subtitle,
                                iconSize: iconSize,
                                iconFrame: userUi.iconFrame,
                                accent: userUi.accentColor,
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
    final accent = ref.watch(userUiPrefsProvider.select((p) => p.accentColor));
    final items = [
      ('التذكيرات', Icons.notifications_active_rounded, '/reminders', accent),
      (
        'أوقات الصلاة',
        Icons.access_time_filled_rounded,
        '/prayer',
        const Color(0xFF1565A8)
      ),
      (
        'المساعد الذكي',
        Icons.auto_awesome_rounded,
        '/assistant',
        const Color(0xFF2E7D32)
      ),
      ('القبلة', Icons.explore_rounded, '/qibla', const Color(0xFFB8922A)),
    ];
    return Row(
      children: List.generate(items.length, (i) {
        final item = items[i];
        final surface = isDark ? const Color(0xFF132033) : Colors.white;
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
                          : const Color(0xFFE3E8EF),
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
                        style: GoogleFonts.amiri(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A1A1A),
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

  Widget _buildSectionHeader(bool isDark, int count) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFB8922A).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.grid_view_rounded,
              size: 17, color: Color(0xFFB8922A)),
        ),
        const SizedBox(width: 8),
        Text(
          'أقسام التطبيق',
          style: GoogleFonts.amiri(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: (isDark ? Colors.white : const Color(0xFF1565A8))
                .withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count قسماً',
            style: GoogleFonts.amiri(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : const Color(0xFF1565A8),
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
            const Icon(Icons.campaign_rounded,
                color: Color(0xFFB8922A), size: 20),
            const SizedBox(width: 6),
            Text(
              'تذكيرات وإعلانات',
              style: GoogleFonts.amiri(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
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
              color: isDark ? const Color(0xFF132033) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFB8922A).withValues(alpha: 0.4),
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
                        style: GoogleFonts.amiri(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color:
                              isDark ? Colors.white : const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        a['body'] ?? '',
                        style: GoogleFonts.amiri(
                          fontSize: 13.5,
                          color:
                              isDark ? Colors.white70 : const Color(0xFF555555),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/app_banner.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1565A8),
                      Color(0xFF2180CC),
                      Color(0xFF42A5F5)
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
                    Color(0x660B1623),
                    Color(0x990B1623),
                    Color(0xCC1565A8)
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
                    const Icon(Icons.calendar_today_rounded,
                        color: Color(0xFFF1DBA8), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            prayer.gregorianDateLabel,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.amiri(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            prayer.hijriDateLabel,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.amiri(
                              color: const Color(0xFFF1DBA8),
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
                  'الصلاة التالية',
                  style: GoogleFonts.amiri(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  prayer.nextPrayerNameAr,
                  style: GoogleFonts.amiri(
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
                        style: GoogleFonts.amiri(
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
                      ? 'الساعة ${PrayerTimeService.formatTime(prayer.nextPrayerTime!, true)}'
                      : (prayer.error ?? 'جارٍ تحديد الموقع...'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(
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
        isDark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE1E7EF);
    final icon = Image.asset(
      iconPath,
      width: iconSize,
      height: iconSize,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.auto_stories_rounded,
          color: isDark ? Colors.white54 : const Color(0xFF1565A8),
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
                    ? const [Color(0xFF162A40), Color(0xFF101D2E)]
                    : const [Color(0xFFFFFFFF), Color(0xFFF6F9FD)],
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
                  style: GoogleFonts.amiri(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF16283C),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.amiri(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : const Color(0xFF6B7788),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF132033) : Colors.white;
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);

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
                    'الإعدادات',
                    style: GoogleFonts.amiri(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.dashboard_rounded,
                        color: Color(0xFF1565A8)),
                    title: Text('لوحة التحكم (دخول المشرف)',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('إدارة المستخدمين والمحتوى والإعدادات',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/dashboard');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_rounded,
                        color: Color(0xFFB8922A)),
                    title: Text('الأذان والتذكيرات',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('تنبيهات الصلاة والصلوات والأذكار',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/reminders');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.palette_rounded,
                        color: Color(0xFF1565A8)),
                    title: Text('تخصيص الواجهة (لكل مستخدم)',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('الثيم والألوان والخط وترتيب الأقسام',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/appearance');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading:
                        const Icon(Icons.sync_rounded, color: Color(0xFF2E7D32)),
                    title: Text('المزامنة والحساب',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('المزامنة بين الأجهزة وإدارة الجلسة',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/sync');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading:
                        const Icon(Icons.my_location, color: Color(0xFF1565A8)),
                    title: Text('تحديث الموقع',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('الحصول على الموقع الحالي',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      ref.read(prayerProvider.notifier).refreshLocation();
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_city,
                        color: Color(0xFF1565A8)),
                    title: Text('اختيار مدينة',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('تحديد مدينة يدوياً',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/prayer');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.auto_awesome,
                        color: Color(0xFFB8922A)),
                    title: Text('المساعد الذكي',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('اسأل في أساسيات الإسلام والأذكار والأدعية',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/assistant');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.contact_support_outlined,
                        color: Color(0xFFB8922A)),
                    title: Text('تواصل مع المطور',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('مهندس اسلام حمدى - معلومات التواصل والدعم',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context.push('/contact');
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('الوضع الليلي',
                        style: GoogleFonts.amiri(fontSize: 16)),
                    subtitle: Text('تفعيل الوضع الداكن',
                        style: GoogleFonts.amiri(fontSize: 12)),
                    value: Theme.of(context).brightness == Brightness.dark,
                    onChanged: (value) {
                      ref.read(themeModeProvider.notifier).toggleTheme();
                    },
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'سراج · رفيقك اليومي إلى الخير · الإصدار 2.0.0',
                      style: GoogleFonts.amiri(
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
