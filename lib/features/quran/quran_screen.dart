import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_l10n.dart';
import '../../core/responsive/responsive.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';

class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = Responsive.width(context);
    final compact = width < 600;
    final tileExtent = width < 380 ? 224.0 : (width < 600 ? 212.0 : 206.0);
    final spacing = width < 360 ? 10.0 : (compact ? 14.0 : 16.0);
    final l = context.l10n;
    return Scaffold(
      backgroundColor:
          AppColors.scaffoldColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: compact ? 168 : 200,
            pinned: true,
            backgroundColor: AppColors.appBar,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.appBar, AppColors.primaryDark]),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book_rounded,
                            size: compact ? 44 : 60,
                            color: AppColors.accent),
                        SizedBox(height: compact ? 8 : 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l.t('القرآن الكريم', 'The Holy Qur’an'),
                              style: AppText.amiri(
                                  fontSize: compact ? 26 : 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ),
                        SizedBox(height: compact ? 4 : 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                              style: AppText.amiri(
                                  fontSize: compact ? 14 : 16,
                                  color: AppColors.accent,
                                  fontStyle: FontStyle.italic)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(spacing),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                mainAxisExtent: tileExtent,
              ),
              delegate: SliverChildListDelegate([
                _buildQuranCard(
                    context,
                    l.t('المصحف الشريف', 'The Holy Mushaf'),
                    l.t('قراءة مع المشايخ', 'Read with reciters'),
                    Icons.auto_stories,
                    AppColors.primaryLight,
                    '/quran-reader',
                    true),
                _buildQuranCard(
                    context,
                    l.t('اختبار الحفظ', 'Memorization Test'),
                    l.t('تسميع ذكي', 'Smart recitation'),
                    Icons.psychology,
                    AppColors.primaryLight,
                    '/memorization',
                    true),
                _buildQuranCard(
                    context,
                    l.t('الورد اليومي', 'Daily Wird'),
                    l.t('متابعة الختم', 'Khatam tracker'),
                    Icons.book_online,
                    AppColors.success,
                    '/quran-tracker',
                    false),
                _buildQuranCard(
                    context,
                    l.t('التفسير', 'Tafsir'),
                    l.t('كتب التفسير', 'Tafsir books'),
                    Icons.translate,
                    AppColors.warning,
                    '/tafsir',
                    false),
                _buildQuranCard(
                    context,
                    l.t('فضائل السور', 'Virtues of Surahs'),
                    l.t('أحاديث وفضل', 'Hadith & virtues'),
                    Icons.star_outline,
                    AppColors.danger,
                    '/fadael',
                    false),
                _buildQuranCard(
                    context,
                    l.t('أحكام التجويد', 'Tajweed Rules'),
                    l.t('الإعراب والتجويد', 'Grammar & tajweed'),
                    Icons.format_quote,
                    AppColors.primaryLight,
                    '/tajweed',
                    false),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuranCard(BuildContext context, String title, String subtitle,
      IconData icon, Color color, String route, bool isPrimary) {
    final compact = Responsive.width(context) < 400;
    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPrimary
                  ? [color, color.withOpacity(0.7)]
                  : [color.withOpacity(0.15), color.withOpacity(0.05)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: isPrimary ? Colors.transparent : color.withOpacity(0.3),
              width: 1.5),
          boxShadow: [
            BoxShadow(
                color: color.withOpacity(isPrimary ? 0.4 : 0.1),
                blurRadius: isPrimary ? 20 : 10,
                offset: const Offset(0, 8))
          ],
        ),
        child: Center(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    padding: EdgeInsets.all(compact ? 11 : 16),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(isPrimary ? 0.2 : 0.1),
                        shape: BoxShape.circle),
                    child: Icon(icon,
                        size: compact ? 32 : (isPrimary ? 45 : 40),
                        color: isPrimary ? Colors.white : color)),
                SizedBox(height: compact ? 10 : 16),
                Text(title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.amiri(
                        fontSize: isPrimary ? 21 : 19,
                        fontWeight: FontWeight.bold,
                        color: isPrimary ? Colors.white : color,
                        height: 1.25)),
                const SizedBox(height: 6),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(subtitle,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.amiri(
                            fontSize: 13,
                            color: isPrimary
                                ? Colors.white.withOpacity(0.9)
                                : color.withOpacity(0.8),
                            height: 1.35))),
                if (isPrimary) ...[
                  const SizedBox(height: 12),
                  Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(
                          context.l10n.t('ابدأ الآن', 'Start now'),
                          style: AppText.amiri(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: color)))
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
