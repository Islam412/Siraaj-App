import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../data/best_deeds_data.dart';

class BestDeedsScreen extends StatefulWidget {
  const BestDeedsScreen({super.key});

  @override
  State<BestDeedsScreen> createState() => _BestDeedsScreenState();
}

class _BestDeedsScreenState extends State<BestDeedsScreen> {
  static const List<String> _hijriMonths = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> _hijriMonthsEn = [
    'Muharram',
    'Safar',
    'Rabi’ al-Awwal',
    'Rabi’ al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhirah',
    'Rajab',
    'Sha’ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi’dah',
    'Dhu al-Hijjah',
  ];

  late HijriCalendar _hijri;
  late String _selectedId;
  late String _currentId;

  @override
  void initState() {
    super.initState();
    HijriCalendar.setLocal('ar');
    _hijri = HijriCalendar.now();
    _currentId = currentBestDeedsOccasionId(
      month: _hijri.hMonth,
      day: _hijri.hDay,
    );
    _selectedId = _currentId;
  }

  String _hijriDateLabelFor(bool isEn) {
    final months = isEn ? _hijriMonthsEn : _hijriMonths;
    final month = _hijri.hMonth >= 1 && _hijri.hMonth <= 12
        ? months[_hijri.hMonth - 1]
        : '';
    return isEn
        ? '${_hijri.hDay} $month ${_hijri.hYear} AH'
        : '${_hijri.hDay} $month ${_hijri.hYear} هـ';
  }

  BestDeedsOccasion get _selected => kBestDeedsOccasions.firstWhere(
        (o) => o.id == _selectedId,
        orElse: () => kBestDeedsOccasions.first,
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selected;
    final l = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.appBar : AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: ResponsiveAppBarTitle(
          icon: Icons.favorite_rounded,
          iconColor: AppColors.accentSoft,
          title: 'أحب الأعمال إلى الله',
          fontSize: 20,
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
                _buildSeasonHeader(context, isDark),
                const SizedBox(height: 14),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kBestDeedsOccasions.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final occasion = kBestDeedsOccasions[index];
                      final selectedChip = occasion.id == _selectedId;
                      return ChoiceChip(
                        selected: selectedChip,
                        selectedColor: AppColors.accent.withValues(alpha: 0.22),
                        avatar: Icon(
                          occasion.icon,
                          size: 17,
                          color: selectedChip
                              ? AppColors.accent
                              : AppColors.muted,
                        ),
                        label: Text(
                          occasion.title,
                          style: AppText.amiri(
                            fontSize: 13,
                            fontWeight: selectedChip
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: AppColors.text,
                          ),
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedId = occasion.id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _buildOccasionHeader(context, selected, isDark),
                const SizedBox(height: 12),
                ...List.generate(
                  selected.items.length,
                  (index) => _buildDeedCard(
                    index + 1,
                    selected.items[index],
                    isDark,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.offline_pin_rounded,
                        size: 16, color: AppColors.muted),
                    const SizedBox(width: 6),
                    Text(
                      l.t(
                        'محتوى محلي يعمل بدون إنترنت · الأدلة من القرآن والسنة',
                        'Offline local content · Evidence from Qur’an & Sunnah',
                      ),
                      style: AppText.amiri(
                        fontSize: 12,
                        color: AppColors.muted,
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

  Widget _buildSeasonHeader(BuildContext context, bool isDark) {
    final l = context.l10n;
    final current = kBestDeedsOccasions.firstWhere(
      (o) => o.id == _currentId,
      orElse: () => kBestDeedsOccasions.first,
    );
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
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(current.icon, color: AppColors.accentSoft, size: 27),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.t(
                    'الموسم الحالي · ${_hijriDateLabelFor(false)}',
                    'Current season · ${_hijriDateLabelFor(true)}',
                  ),
                  style: AppText.amiri(
                    fontSize: 12.5,
                    color: AppColors.accentSoft,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  current.title,
                  style: AppText.amiri(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  current.subtitle,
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
    );
  }

  Widget _buildOccasionHeader(
      BuildContext context, BestDeedsOccasion occasion, bool isDark) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(occasion.icon, color: AppColors.accent, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  occasion.title,
                  style: AppText.amiri(
                    fontSize: 16.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.t(
                    '${occasion.subtitle} · ${occasion.items.length} أعمال عملية',
                    '${occasion.items.length} practical deeds',
                  ),
                  style: AppText.amiri(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeedCard(int number, BestDeedItem item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: AppText.amiri(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.title,
                  style: AppText.amiri(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.detail,
            style: AppText.amiri(
              fontSize: 14,
              color: AppColors.text,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: isDark ? 0.10 : 0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.format_quote_rounded,
                    size: 18, color: AppColors.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.evidence,
                    style: AppText.amiri(
                      fontSize: 12.5,
                      color: AppColors.muted,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
