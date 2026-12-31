import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_providers.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/ui/appearance_models.dart';
import '../../../core/ui/appearance_providers.dart';
import '../../../core/ui/app_icon_image.dart';
import '../../../core/ui/icon_picker_dialog.dart';
import '../widgets/appearance_widgets.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.t('إعادة ضبط تخصيصي', 'Reset my customization'),
            style: AppText.amiri(fontWeight: FontWeight.bold)),
        content: Text(
          l.t(
            'سيتم إرجاع الثيم واللون والخط وحجم الخط وشكل الحواف وأيقونات الأقسام وترتيب الأقسام وإخفاء الأقسام إلى الوضع الافتراضي لحسابك فقط. لن يتأثر أي مستخدم آخر.',
            'Theme, colors, fonts, font size, corners, section icons, section order and hidden sections will be reset to defaults for your account only. No other user is affected.',
          ),
          style: AppText.amiri(fontSize: 14.5, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.t('إلغاء', 'Cancel'), style: AppText.amiri()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l.t('إعادة الضبط', 'Reset'), style: AppText.amiri()),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(userUiPrefsProvider.notifier).reset();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l.t('تمت إعادة ضبط تخصيص الواجهة',
                'Appearance customization has been reset'),
            style: AppText.amiri(),
          ),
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
    final effective = ref.watch(effectiveAppearanceProvider);
    final accent = AppColors.accent;

    final surface = AppColors.surface;
    final text = AppColors.text;
    final muted = AppColors.muted;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : AppColors.border;

    final order = userUi.effectiveOrder();
    final features =
        order.map(featureByRoute).whereType<AppFeature>().toList();
    final user = auth.currentUser;
    final l = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.appBar : AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: ResponsiveAppBarTitle(
          icon: Icons.palette_rounded,
          iconColor: AppColors.accentSoft,
          title: 'تخصيص الواجهة',
          fontSize: 20,
        ),
        actions: [
          IconButton(
            tooltip: l.t('الحساب والمزامنة', 'Account & sync'),
            icon: Icon(Icons.sync_rounded, color: AppColors.accentSoft),
            onPressed: () => context.push('/sync'),
          ),
          IconButton(
            tooltip: l.t('إعادة ضبط تخصيصي', 'Reset my customization'),
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: () => _confirmReset(context, ref),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: Responsive.pageInsets(context, top: 14, bottom: 34),
            children: [
              _accountCard(context, user, auth, isDark),
              const SizedBox(height: 14),
              _sectionCard(
                surface: surface,
                border: border,
                title: l.t('معاينة حية فورية', 'Live preview'),
                icon: Icons.visibility_rounded,
                accent: accent,
                text: text,
                muted: muted,
                child: LiveAppearancePreview(effective: effective),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                surface: surface,
                border: border,
                title: l.t('المظهر والألوان', 'Theme & colors'),
                icon: Icons.brightness_6_rounded,
                accent: accent,
                text: text,
                muted: muted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (effective.fromGlobal || globalUi.hasAppearanceOverride)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              globalUi.forceAppearance
                                  ? Icons.lock_rounded
                                  : Icons.campaign_rounded,
                              color: accent,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                globalUi.forceAppearance
                                    ? l.t(
                                        'المظهر العام مفروض من الإدارة على جميع الأجهزة.',
                                        'The admin appearance is enforced on all devices.',
                                      )
                                    : l.t(
                                        'هناك مظهر عام تحدده الإدارة. يمكنك اتباعه أو تخصيص واجهتك بشكل مستقل.',
                                        'An admin appearance is available. Follow it or customize your own UI independently.',
                                      ),
                                style: AppText.amiri(
                                  fontSize: 12.5,
                                  color: text,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (!globalUi.forceAppearance)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: accent,
                        title: Text(
                          l.t('اتباع المظهر العام للإدارة',
                              'Follow the admin global appearance'),
                          style: AppText.amiri(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: text,
                          ),
                        ),
                        subtitle: Text(
                          l.t(
                            'عند التفعيل تُطبَّق إعدادات الإدارة تلقائياً، وأي تعديل يدوي هنا يجعل تخصيصك مستقلاً.',
                            'When enabled, admin settings apply automatically; any manual change here makes your customization independent.',
                          ),
                          style: AppText.amiri(fontSize: 12, color: muted),
                        ),
                        value: userUi.followGlobalAppearance,
                        onChanged: (v) => ref
                            .read(userUiPrefsProvider.notifier)
                            .setFollowGlobal(v),
                      ),
                    const Divider(height: 22),
                    _label(l.t('نمط الألوان', 'Color mode'), text),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kThemeModeOptions.map((mode) {
                        final selected = effective.themeMode == mode;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: accent.withValues(alpha: 0.22),
                          label: Text(
                            themeModeLabel(mode, isEn: l.isEnglish),
                            style: AppText.amiri(
                              color: text,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          onSelected: (_) => ref
                              .read(userUiPrefsProvider.notifier)
                              .setThemeModeId(mode),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    _label(
                        l.t('لوحة الألوان الكاملة (الواجهة كاملة)',
                            'Full color palette (whole UI)'),
                        text),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          List.generate(kColorPaletteOptions.length, (index) {
                        final option = kColorPaletteOptions[index];
                        final selected = effective.paletteIndex == index;
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => ref
                              .read(userUiPrefsProvider.notifier)
                              .setPaletteIndex(index),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: option.primary
                                  .withValues(alpha: selected ? 0.22 : 0.07),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? option.primary
                                    : option.primary.withValues(alpha: 0.3),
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
                                    color: option.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l.paletteLabel(option.label),
                                  style: AppText.amiri(
                                    fontSize: 13,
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
                    _label(l.t('لون التمييز', 'Accent color'), text),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(kAccentOptions.length, (index) {
                        final option = kAccentOptions[index];
                        final selected = effective.accentIndex == index;
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => ref
                              .read(userUiPrefsProvider.notifier)
                              .setAccentIndex(index),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: option.color
                                  .withValues(alpha: selected ? 0.22 : 0.07),
                              borderRadius: BorderRadius.circular(20),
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
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: option.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l.accentLabel(option.label),
                                  style: AppText.amiri(
                                    fontSize: 13,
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
                    const SizedBox(height: 18),
                    AppearanceExtraControls(
                      primaryColor: userUi.primaryColorValue,
                      accentColor: userUi.accentColorValue,
                      backgroundColor: userUi.backgroundColorValue,
                      surfaceColor: userUi.surfaceColorValue,
                      fieldColor: userUi.fieldColorValue,
                      textColor: userUi.textColorValue,
                      headingFontFamily: userUi.headingFontFamily,
                      inputStyle: userUi.safeInputStyle,
                      backgroundStyle: userUi.safeBackgroundStyle,
                      fallbackPrimary:
                          kColorPaletteOptions[effective.paletteIndex].primary,
                      fallbackAccent: kAccentOptions[effective.accentIndex].color,
                      fallbackBackground: _basePalette(effective).background,
                      fallbackSurface: _basePalette(effective).surface,
                      fallbackField: _basePalette(effective).surfaceAlt,
                      fallbackText: _basePalette(effective).text,
                      text: text,
                      muted: muted,
                      border: border,
                      accent: accent,
                      onPrimaryColorChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setPrimaryColor(v),
                      onAccentColorChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setAccentColor(v),
                      onBackgroundColorChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setBackgroundColor(v),
                      onSurfaceColorChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setSurfaceColor(v),
                      onFieldColorChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setFieldColor(v),
                      onTextColorChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setTextColor(v),
                      onHeadingFontChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setHeadingFontFamily(v),
                      onInputStyleChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setInputStyle(v),
                      onBackgroundStyleChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setBackgroundStyle(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                surface: surface,
                border: border,
                title: l.t('الخط والشكل والحجم', 'Font, shape & size'),
                icon: Icons.format_paint_rounded,
                accent: accent,
                text: text,
                muted: muted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _label(
                        l.t('نوع الخط (خطوط مضمّنة تعمل بدون إنترنت)',
                            'Font family (bundled, offline)'),
                        text),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kFontFamilyOptions.map((option) {
                        final selected = effective.fontFamily == option.id;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: accent.withValues(alpha: 0.22),
                          label: Text(
                            l.fontLabel(option.label),
                            style: TextStyle(
                              fontFamily: option.id,
                              fontSize: 14,
                              color: text,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          onSelected: (_) => ref
                              .read(userUiPrefsProvider.notifier)
                              .setFontFamily(option.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                      ),
                      child: Text(
                        'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ — معاينة الخط والشكل',
                        textAlign: TextAlign.center,
                        style: AppText.amiri(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _label(
                        l.t(
                          'حجم الخط: ${(effective.fontScale * 100).round()}%',
                          'Font size: ${(effective.fontScale * 100).round()}%',
                        ),
                        text),
                    Slider(
                      value: effective.fontScale.clamp(0.85, 1.45),
                      min: 0.85,
                      max: 1.45,
                      divisions: 12,
                      activeColor: accent,
                      label: '${(effective.fontScale * 100).round()}%',
                      onChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setFontScale(v),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        (0.9, l.t('صغير', 'Small')),
                        (1.0, l.t('عادي', 'Normal')),
                        (1.15, l.t('كبير', 'Large')),
                        (1.3, l.t('كبير جداً', 'Extra large')),
                      ].map((item) {
                        final selected =
                            (effective.fontScale - item.$1).abs() < 0.02;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: accent.withValues(alpha: 0.22),
                          label: Text(
                            item.$2,
                            style: AppText.amiri(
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
                    _label(
                        l.t('شكل الحواف والأزرار', 'Corner & button shape'),
                        text),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kCornerStyleOptions.map((option) {
                        final selected = effective.cornerStyle == option.id;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: accent.withValues(alpha: 0.22),
                          label: Text(
                            l.cornerLabel(option.label),
                            style: AppText.amiri(
                              color: text,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          onSelected: (_) => ref
                              .read(userUiPrefsProvider.notifier)
                              .setCornerStyle(option.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    _label(l.t('شكل إطار الأيقونات', 'Icon frame style'), text),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kIconFrameOptions.map((frame) {
                        final selected = effective.iconFrame == frame;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: accent.withValues(alpha: 0.22),
                          label: Text(
                            iconFrameLabel(frame, isEn: l.isEnglish),
                            style: AppText.amiri(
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
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: accent,
                      title: Text(
                        l.t('تقليل الحركة والانتقالات',
                            'Reduce motion and transitions'),
                        style: AppText.amiri(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: text,
                        ),
                      ),
                      value: effective.reducedMotion,
                      onChanged: (v) => ref
                          .read(userUiPrefsProvider.notifier)
                          .setReducedMotion(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                surface: surface,
                border: border,
                title: l.t('أقسام الرئيسية', 'Home sections'),
                icon: Icons.grid_view_rounded,
                accent: accent,
                text: text,
                muted: muted,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.t(
                        'رتب الأقسام كما تحب، وغيّر أيقونة أي قسم من مجموعة الأيقونات الثابتة، أو أخفِ ما لا تحتاجه. هذا التخصيص خاص بحسابك فقط.',
                        'Reorder sections, change any section icon from the fixed icon set, or hide what you do not need. This customization is private to your account.',
                      ),
                      style: AppText.amiri(fontSize: 12.5, color: muted),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(features.length, (index) {
                      final feature = features[index];
                      final globallyHidden = !globalUi.isVisible(feature.route);
                      final visible =
                          !userUi.isHidden(feature.route) && !globallyHidden;
                      final icon = userUi.iconFor(
                        feature.route,
                        globalUi,
                        feature.iconAsset,
                      );
                      final userOverridden =
                          userUi.iconOverrides.containsKey(feature.route);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.04)
                              : AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SiraajIconImage(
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
                                    feature.titleForLocale(l.isEnglish),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.amiri(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: text,
                                    ),
                                  ),
                                  if (globallyHidden)
                                    Text(
                                      l.t('مخفي من قِبل الإدارة',
                                          'Hidden by admin'),
                                      style: AppText.amiri(
                                        fontSize: 11.5,
                                        color: Colors.redAccent,
                                      ),
                                    )
                                  else if (userOverridden)
                                    Text(
                                      l.t('أيقونة مخصصة لحسابك',
                                          'Custom icon for your account'),
                                      style: AppText.amiri(
                                        fontSize: 11.5,
                                        color: accent,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l.t('تغيير أيقونة القسم',
                                  'Change section icon'),
                              visualDensity: VisualDensity.compact,
                              onPressed: () async {
                                final chosen =
                                    await showSiraajIconPickerDialog(
                                  context: context,
                                  title: l.t(
                                    'أيقونة قسم ${feature.titleForLocale(l.isEnglish)}',
                                    'Icon for ${feature.titleForLocale(true)} section',
                                  ),
                                  subtitle: l.t(
                                    'اختر من الأيقونات الثابتة؛ يُحفظ اختيارك لحسابك فقط.',
                                    'Pick from the fixed icon set; your choice is saved for your account only.',
                                  ),
                                  currentIcon: icon,
                                  allowUpload: false,
                                  surface: surface,
                                  text: text,
                                  muted: muted,
                                  accent: accent,
                                  border: border,
                                );
                                if (chosen == null) return;
                                await ref
                                    .read(userUiPrefsProvider.notifier)
                                    .setUserIcon(
                                      feature.route,
                                      chosen.isEmpty ? null : chosen,
                                    );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        chosen.isEmpty
                                            ? l.t(
                                                'تمت استعادة الأيقونة الافتراضية',
                                                'Default icon restored',
                                              )
                                            : l.t(
                                                'تم تغيير أيقونة القسم',
                                                'Section icon updated',
                                              ),
                                        style: AppText.amiri(),
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                Icons.image_search_rounded,
                                color: accent,
                                size: 21,
                              ),
                            ),
                            IconButton(
                              tooltip: l.t('تحريك للأعلى', 'Move up'),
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
                              tooltip: l.t('تحريك للأسفل', 'Move down'),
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

  SiraajPalette _basePalette(EffectiveAppearance effective) {
    final brightness = effective.themeMode == 'system'
        ? WidgetsBinding.instance.platformDispatcher.platformBrightness
        : (effective.themeMode == 'dark'
            ? Brightness.dark
            : Brightness.light);
    return SiraajPalette.resolve(
      isDark: brightness == Brightness.dark,
      primarySeed: kColorPaletteOptions[effective.paletteIndex].primary,
      accentSeed: kAccentOptions[effective.accentIndex].color,
    );
  }

  Widget _label(String text, Color color) => Text(
        text,
        style: AppText.amiri(
          fontSize: 14.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      );

  Widget _accountCard(
    BuildContext context,
    dynamic user,
    AuthState auth,
    bool isDark,
  ) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.appBar, AppColors.primaryDark]
              : [AppColors.primary, AppColors.primaryLight],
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
                  color: AppColors.accentSoft,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user == null
                          ? l.t('وضع الزائر', 'Guest mode')
                          : '${user.displayName} · ${auth.currentRoleName}',
                      style: AppText.amiri(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user == null
                          ? l.t(
                              'التخصيص محفوظ لهذا الجهاز كزائر. سجّل الدخول ليصبح لكل حساب تخصيصه المستقل.',
                              'Customization is saved for this device as a guest. Sign in to keep independent customization per account.',
                            )
                          : l.t(
                              'تخصيصك خاص بحسابك وحدك ولا يتأثر أو يؤثر على أي مستخدم آخر.',
                              'Your customization is private to your account and never affects or is affected by other users.',
                            ),
                      style: AppText.amiri(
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
                user == null
                    ? l.t('تسجيل الدخول والمزامنة', 'Sign in & sync')
                    : l.t('إدارة الحساب والمزامنة', 'Manage account & sync'),
                style: AppText.amiri(fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onPrimary,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.65)),
                backgroundColor: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.t(
              'الإدارة قد تغيّر المظهر العام أو الأيقونات أو إخفاء قسم للجميع حسب الصلاحيات؛ تُطبَّق التغييرات تلقائياً على كل الأجهزة المتصلة.',
              'Admins may change global appearance, icons or hide a section for everyone based on permissions; changes apply automatically to every connected device.',
            ),
            style: AppText.amiri(
              fontSize: 11.5,
              color: Colors.white.withValues(alpha: 0.75),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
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
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppText.amiri(
                    fontSize: 17,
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
