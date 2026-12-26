import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/auth/auth_providers.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/ui/appearance_models.dart';
import '../../../core/ui/appearance_providers.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('إعادة ضبط تخصيصي',
            style: GoogleFonts.amiri(fontWeight: FontWeight.bold)),
        content: Text(
          'سيتم إرجاع الثيم واللون وحجم الخط وترتيب الأقسام وإخفاء الأقسام إلى الوضع الافتراضي لحسابك فقط. لن يتأثر أي مستخدم آخر.',
          style: GoogleFonts.amiri(fontSize: 14.5, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('إلغاء', style: GoogleFonts.amiri()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('إعادة الضبط', style: GoogleFonts.amiri()),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(userUiPrefsProvider.notifier).reset();
    await ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تمت إعادة ضبط تخصيص الواجهة',
              style: GoogleFonts.amiri()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = ref.watch(authProvider);
    final userUi = ref.watch(userUiPrefsProvider);
    final globalUi = ref.watch(globalUiConfigProvider);
    final accent = userUi.accentColor;

    final bg = isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8);
    final surface = isDark ? const Color(0xFF132033) : Colors.white;
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFFE1E6EE);

    final order = userUi.effectiveOrder();
    final features = order
        .map(featureByRoute)
        .whereType<AppFeature>()
        .toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const ResponsiveAppBarTitle(
          icon: Icons.palette_rounded,
          iconColor: Color(0xFFF1DBA8),
          title: 'تخصيص الواجهة',
          fontSize: 20,
        ),
        actions: [
          IconButton(
            tooltip: 'الحساب والمزامنة',
            icon: const Icon(Icons.sync_rounded, color: Color(0xFFF1DBA8)),
            onPressed: () => context.push('/sync'),
          ),
          IconButton(
            tooltip: 'إعادة ضبط تخصيصي',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: () => _confirmReset(context, ref),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: Responsive.pageInsets(context, top: 14, bottom: 34),
            children: [
              _buildAccountCard(context, auth, isDark),
              const SizedBox(height: 14),
              _buildSectionCard(
                surface: surface,
                border: border,
                title: 'المظهر العام',
                icon: Icons.brightness_6_rounded,
                accent: accent,
                text: text,
                muted: muted,
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: accent,
                      title: Text(
                        'الوضع الليلي',
                        style: GoogleFonts.amiri(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                      subtitle: Text(
                        'اختيارك محفوظ لهذا الحساب فقط.',
                        style: GoogleFonts.amiri(fontSize: 12.5, color: muted),
                      ),
                      value: isDark,
                      onChanged: (value) {
                        ref.read(themeModeProvider.notifier).setThemeMode(
                              value ? ThemeMode.dark : ThemeMode.light,
                            );
                      },
                    ),
                    const Divider(height: 22),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'لون التمييز',
                        style: GoogleFonts.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(kAccentOptions.length, (index) {
                        final option = kAccentOptions[index];
                        final selected = userUi.safeAccentIndex == index;
                        return InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => ref
                              .read(userUiPrefsProvider.notifier)
                              .setAccentIndex(index),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11, vertical: 7),
                            decoration: BoxDecoration(
                              color: option.color
                                  .withValues(alpha: selected ? 0.22 : 0.08),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: selected
                                    ? option.color
                                    : option.color.withValues(alpha: 0.3),
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 15,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    color: option.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  option.label,
                                  style: GoogleFonts.amiri(
                                    fontSize: 13.5,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'حجم الخط',
                        style: GoogleFonts.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        (0.9, 'صغير'),
                        (1.0, 'عادي'),
                        (1.12, 'كبير'),
                        (1.25, 'كبير جداً'),
                      ].map((item) {
                        final selected =
                            (userUi.fontScale - item.$1).abs() < 0.02;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: accent.withValues(alpha: 0.22),
                          label: Text(
                            item.$2,
                            style: GoogleFonts.amiri(
                              color: text,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          onSelected: (_) => ref
                              .read(userUiPrefsProvider.notifier)
                              .setFontScale(item.$1),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        'شكل إطار الأيقونات',
                        style: GoogleFonts.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kIconFrameOptions.map((frame) {
                        final selected = userUi.iconFrame == frame;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: accent.withValues(alpha: 0.22),
                          label: Text(
                            iconFrameLabel(frame),
                            style: GoogleFonts.amiri(
                              color: text,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          onSelected: (_) => ref
                              .read(userUiPrefsProvider.notifier)
                              .setIconFrame(frame),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _buildSectionCard(
                surface: surface,
                border: border,
                title: 'أقسام الرئيسية',
                icon: Icons.grid_view_rounded,
                accent: accent,
                text: text,
                muted: muted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'رتب الأقسام كما تحب أو أخفِ ما لا تحتاجه. هذا الترتيب خاص بحسابك فقط.',
                      style:
                          GoogleFonts.amiri(fontSize: 12.5, color: muted),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(features.length, (index) {
                      final feature = features[index];
                      final globallyHidden = !globalUi.isVisible(feature.route);
                      final visible =
                          !userUi.isHidden(feature.route) && !globallyHidden;
                      final icon =
                          globalUi.iconFor(feature.route, feature.iconAsset);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.04)
                              : const Color(0xFFF7F9FC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                icon,
                                width: 38,
                                height: 38,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.auto_stories_rounded,
                                  color: accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    feature.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.amiri(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: text,
                                    ),
                                  ),
                                  if (globallyHidden)
                                    Text(
                                      'مخفي من قِبل الإدارة',
                                      style: GoogleFonts.amiri(
                                        fontSize: 11.5,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'تحريك للأعلى',
                              visualDensity: VisualDensity.compact,
                              onPressed: index == 0
                                  ? null
                                  : () => ref
                                      .read(userUiPrefsProvider.notifier)
                                      .moveFeature(feature.route, -1),
                              icon: Icon(
                                Icons.keyboard_arrow_up_rounded,
                                color: text.withValues(alpha: 0.7),
                              ),
                            ),
                            IconButton(
                              tooltip: 'تحريك للأسفل',
                              visualDensity: VisualDensity.compact,
                              onPressed: index == features.length - 1
                                  ? null
                                  : () => ref
                                      .read(userUiPrefsProvider.notifier)
                                      .moveFeature(feature.route, 1),
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: text.withValues(alpha: 0.7),
                              ),
                            ),
                            Switch(
                              activeColor: accent,
                              value: visible,
                              onChanged: globallyHidden
                                  ? null
                                  : (value) => ref
                                      .read(userUiPrefsProvider.notifier)
                                      .setHidden(feature.route, !value),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountCard(
    BuildContext context,
    AuthState auth,
    bool isDark,
  ) {
    final user = auth.currentUser;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF1E3A5F), Color(0xFF0E2A3F)]
              : [const Color(0xFF1565A8), const Color(0xFF2B86D1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  user == null
                      ? Icons.person_outline_rounded
                      : Icons.verified_user_rounded,
                  color: const Color(0xFFF1DBA8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user == null
                          ? 'وضع الزائر'
                          : '${user.displayName} · ${auth.currentRoleName}',
                      style: GoogleFonts.amiri(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user == null
                          ? 'التخصيص محفوظ لهذا الجهاز كزائر. سجّل الدخول ليصبح لكل حساب تخصيصه المستقل.'
                          : 'تخصيصك خاص بحسابك وحدك ولا يتأثر أو يؤثر على أي مستخدم آخر.',
                      style: GoogleFonts.amiri(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/sync'),
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: Text(
                user == null ? 'تسجيل الدخول والمزامنة' : 'إدارة الحساب والمزامنة',
                style: GoogleFonts.amiri(fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.65)),
                backgroundColor: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'الإدارة قد تغيّر أيقونات الأقسام أو تخفي قسماً للجميع حسب الصلاحيات؛ ستظهر هنا تلقائياً.',
            style: GoogleFonts.amiri(
              fontSize: 11.5,
              color: Colors.white.withValues(alpha: 0.75),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required Color surface,
    required Color border,
    required String title,
    required IconData icon,
    required Color accent,
    required Color text,
    required Color muted,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.amiri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
