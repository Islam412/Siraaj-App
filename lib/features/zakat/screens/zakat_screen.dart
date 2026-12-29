import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../data/zakat_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class ZakatScreen extends ConsumerStatefulWidget {
  const ZakatScreen({super.key});

  @override
  ConsumerState<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends ConsumerState<ZakatScreen> {
  // 0 للزكاة، 1 للصدقات
  int _selectedCategory = 0;

  ZakatInfo _toInfo(Map<String, String> m) {
    final sub = (m['subcategory'] ?? '').trim();
    return ZakatInfo(
      title: m['title'] ?? '',
      content: m['content'] ?? '',
      icon: m['icon'] ?? '',
      subcategory: sub.isEmpty ? null : sub,
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final maps = content.loaded ? content.zakat : zakatDefaultMaps();
    final zakatItems = maps
        .where((m) => (m['kind'] ?? 'zakat') == 'zakat')
        .map(_toInfo)
        .toList();
    final sadaqahItems = maps
        .where((m) => (m['kind'] ?? '') == 'sadaqah')
        .map(_toInfo)
        .toList();
    final diff = maps.where((m) => (m['kind'] ?? '') == 'difference').toList();
    final diffTitle = diff.isNotEmpty ? (diff.first['title'] ?? '') : '';
    final diffContent = diff.isNotEmpty ? (diff.first['content'] ?? '') : '';

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.volunteer_activism,
          iconColor: AppColors.accent,
          title: 'الزكاة والصدقات',
          fontSize: 23,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: Responsive.pageInsets(context, bottom: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // بطاقة الفرق بين الزكاة والصدقة
                _buildDifferenceSection(diffTitle, diffContent),

                const SizedBox(height: 16),

                // شريط التبديل (Toggle Switch)
                Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        color: AppColors.accent.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      // زر الزكاة
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedCategory = 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 8),
                            decoration: BoxDecoration(
                              color: _selectedCategory == 0
                                  ? AppColors.success
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                'الزكاة',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.amiri(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedCategory == 0
                                      ? Colors.white
                                      : AppColors.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // زر الصدقات
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedCategory = 1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 8),
                            decoration: BoxDecoration(
                              color: _selectedCategory == 1
                                  ? AppColors.danger
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                'الصدقات',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.amiri(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedCategory == 1
                                      ? Colors.white
                                      : AppColors.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // المحتوى المتغير حسب الاختيار
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _selectedCategory == 0
                      ? _buildZakatContent(zakatItems)
                      : _buildSadaqahContent(sadaqahItems),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDifferenceSection(String diffTitle, String diffContent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows,
                  color: AppColors.accent, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  diffTitle.trim().isEmpty ? 'الفرق باختصار' : diffTitle,
                  style: AppText.amiri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMiniPoint('الزكاة: فرض', Colors.green),
                    _buildMiniPoint('نصاب ومقدار محدد', Colors.green),
                    _buildMiniPoint('8 مصارف شرعية', Colors.green),
                  ],
                ),
              ),
              const VerticalDivider(color: Colors.white24, width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMiniPoint('الصدقة: تطوع', Colors.orange),
                    _buildMiniPoint('أي مقدار وفي أي وقت', Colors.orange),
                    _buildMiniPoint('تجوز لأي شخص', Colors.orange),
                  ],
                ),
              ),
            ],
          ),
          if (diffContent.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _showDifferenceDetails(diffTitle, diffContent),
                icon: const Icon(Icons.menu_book_rounded,
                    color: Colors.white, size: 18),
                label: Text(
                  'عرض الفروق كاملة',
                  style: AppText.amiri(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showDifferenceDetails(String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => ResponsiveSheetBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title.trim().isEmpty ? 'الفرق بين الزكاة والصدقة' : title,
              textAlign: TextAlign.center,
              style: AppText.amiri(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: AppText.amiri(
                fontSize: 15,
                color: AppColors.text,
                height: 1.8,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniPoint(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text,
                style: AppText.amiri(fontSize: 13, color: AppColors.text)),
          ),
        ],
      ),
    );
  }

  Widget _buildZakatContent(List<ZakatInfo> zakatItems) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('أنواع الزكاة', Icons.account_balance_wallet,
            AppColors.success),
        const SizedBox(height: 12),
        GridView(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisExtent: 152,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: zakatItems.map((zakat) {
            return _buildZakatCard(zakat, AppColors.success);
          }).toList(),
        ),
        const SizedBox(height: 20),
        _buildHadithCard(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSadaqahContent(List<ZakatInfo> sadaqahItems) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
            'أنواع الصدقات', Icons.favorite, AppColors.danger),
        const SizedBox(height: 12),
        GridView(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisExtent: 152,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: sadaqahItems.map((sadaqah) {
            return _buildZakatCard(sadaqah, AppColors.danger);
          }).toList(),
        ),
        const SizedBox(height: 20),
        _buildHadithCard(),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: AppText.amiri(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text),
          ),
        ),
      ],
    );
  }

  Widget _buildZakatCard(ZakatInfo info, Color accentColor) {
    return GestureDetector(
      onTap: () => _showDetails(info, accentColor),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surface, AppColors.surfaceAlt],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withOpacity(0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(_getCategoryIcon(info.subcategory ?? ''),
                    color: accentColor, size: 22),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Text(
                  info.title,
                  style: AppText.amiri(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  info.subcategory ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.amiri(
                      fontSize: 10,
                      color: accentColor,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'للمال':
        return Icons.attach_money;
      case 'للشخص':
        return Icons.person;
      case 'للأرض':
        return Icons.landscape;
      case 'للأنعام':
        return Icons.pets;
      case 'للمعادن':
        return Icons.diamond;
      case 'للديون':
        return Icons.credit_card;
      case 'للمتوفى':
        return Icons.bookmark;
      case 'مالية':
        return Icons.account_balance_wallet;
      case 'عن الغير':
        return Icons.group;
      case 'عن المتوفى':
        return Icons.bookmark;
      case 'جارية':
        return Icons.repeat;
      case 'بدنية':
        return Icons.fitness_center;
      case 'كفارات':
        return Icons.gavel;
      case 'متنوعة':
        return Icons.category;
      default:
        return Icons.info;
    }
  }

  void _showDetails(ZakatInfo info, Color accentColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => ResponsiveSheetBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(_getCategoryIcon(info.subcategory ?? ''),
                  color: accentColor, size: 45),
            ),
            const SizedBox(height: 20),
            Text(
              info.title,
              style: AppText.amiri(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            if (info.subcategory != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(info.subcategory!,
                    textAlign: TextAlign.center,
                    style: AppText.amiri(
                        fontSize: 13,
                        color: accentColor,
                        fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: accentColor.withOpacity(0.3)),
              ),
              child: Text(
                info.content,
                style: AppText.amiri(
                    fontSize: 17, color: AppColors.text, height: 1.9),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHadithCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [AppColors.accent, AppColors.accentDark]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.format_quote, color: Colors.white, size: 28),
          const SizedBox(height: 12),
          Text(
            'ما نقصت صدقة من مال',
            style: AppText.amiri(
                fontSize: 22,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '(رواه مسلم)',
            style: AppText.amiri(
                fontSize: 13, color: Colors.white.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}
