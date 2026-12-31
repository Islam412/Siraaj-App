import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../data/sunnah_data.dart';

class SunnahScreen extends StatefulWidget {
  const SunnahScreen({super.key});

  @override
  State<SunnahScreen> createState() => _SunnahScreenState();
}

class _SunnahScreenState extends State<SunnahScreen> {
  final Set<String> _done = <String>{};
  bool _loaded = false;
  late final String _storageKey;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final dateKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _storageKey = 'siraaj_sunnah_progress_v1_$dateKey';
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_storageKey) ?? const <String>[];
    if (!mounted) return;
    setState(() {
      _done
        ..clear()
        ..addAll(saved);
      _loaded = true;
    });
  }

  Future<void> _toggle(String id, bool value) async {
    setState(() {
      if (value) {
        _done.add(id);
      } else {
        _done.remove(id);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, _done.toList()..sort());
  }

  int get _total => totalSunnahItems();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final doneCount = _done.length.clamp(0, _total);
    final progress = _total == 0 ? 0.0 : doneCount / _total;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.appBar : AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: ResponsiveAppBarTitle(
          icon: Icons.directions_walk_rounded,
          iconColor: AppColors.accentSoft,
          title: 'تعالوا نعيش على السنة',
          fontSize: 19,
        ),
      ),
      body: SingleChildScrollView(
        padding: Responsive.pageInsets(context, top: 14, bottom: 30),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(context, isDark, doneCount, progress),
                const SizedBox(height: 14),
                ...List.generate(
                  kSunnahCategories.length,
                  (index) => _buildCategory(
                    kSunnahCategories[index],
                    isDark,
                    initiallyExpanded: index == 0,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.offline_pin_rounded,
                        size: 16, color: AppColors.muted),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        context.l10n.t(
                          'كل السنن والأدلة محفوظة داخل التطبيق · يعمل بدون إنترنت',
                          'All Sunnahs and evidences are bundled · Works offline',
                        ),
                        textAlign: TextAlign.center,
                        style: AppText.amiri(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero(
    BuildContext context,
    bool isDark,
    int doneCount,
    double progress,
  ) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isDark
              ? [AppColors.primaryDark, AppColors.primary]
              : [AppColors.primary, AppColors.primaryLight],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.directions_walk_rounded,
                    color: AppColors.accentSoft, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.t('تعالوا نعيش على سنة النبي ﷺ',
                          'Let us live by the Sunnah of the Prophet ﷺ'),
                      style: AppText.amiri(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.t(
                        'ورد يومي من السنن العملية يجدده القلب والإيمان',
                        'A daily checklist of practical Sunnahs to revive the heart and faith',
                      ),
                      style: AppText.amiri(
                        fontSize: 12.5,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '﴿قُلْ إِن كُنتُمْ تُحِبُّونَ اللَّهَ فَاتَّبِعُونِي يُحْبِبْكُمُ اللَّهُ﴾ [آل عمران: 31]',
              textAlign: TextAlign.center,
              style: AppText.amiri(
                fontSize: 13.5,
                color: Colors.white,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                l.t('ورد اليوم: $doneCount من $_total',
                    'Today: $doneCount of $_total'),
                style: AppText.amiri(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: AppText.amiri(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accentSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.accentSoft,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _loaded
                ? l.t(
                    'تُحفظ علامات الإنجاز تلقائياً على جهازك وتتجدد كل يوم.',
                    'Your progress is saved automatically on this device and resets daily.',
                  )
                : l.t('جارٍ تحميل وردك اليومي...',
                    'Loading your daily checklist...'),
            style: AppText.amiri(
              fontSize: 11.5,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(
    SunnahCategory category,
    bool isDark, {
    bool initiallyExpanded = false,
  }) {
    final doneInCategory =
        category.items.where((item) => _done.contains(item.id)).length;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey<String>('sunnah_${category.id}'),
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          iconColor: AppColors.accent,
          collapsedIconColor: AppColors.muted,
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(category.icon, color: AppColors.accent, size: 21),
          ),
          title: Text(
            category.title,
            style: AppText.amiri(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          subtitle: Text(
            '${category.subtitle} · $doneInCategory/${category.items.length}',
            style: AppText.amiri(
              fontSize: 12,
              color: AppColors.muted,
            ),
          ),
          children: category.items.map((item) {
            final checked = _done.contains(item.id);
            return Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: checked
                    ? AppColors.accent.withValues(alpha: isDark ? 0.12 : 0.07)
                    : AppColors.surfaceAlt.withValues(alpha: isDark ? 0.35 : 0.6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: checked
                      ? AppColors.accent.withValues(alpha: 0.45)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : AppColors.border),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _toggle(item.id, !checked),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: checked,
                        activeColor: AppColors.accent,
                        visualDensity: VisualDensity.compact,
                        onChanged: (value) =>
                            _toggle(item.id, value ?? !checked),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: AppText.amiri(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text,
                                decoration: checked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.detail,
                              style: AppText.amiri(
                                fontSize: 13,
                                color: AppColors.text,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.evidence,
                              style: AppText.amiri(
                                fontSize: 11.5,
                                color: AppColors.muted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
