import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/responsive/responsive.dart';

class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = Responsive.width(context);
    final compact = width < 600;
    final tileExtent = width < 380 ? 224.0 : (width < 600 ? 212.0 : 206.0);
    final spacing = width < 360 ? 10.0 : (compact ? 14.0 : 16.0);
    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: compact ? 168 : 200,
            pinned: true,
            backgroundColor: const Color(0xFF1E3A5F),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF1E3A5F), Color(0xFF0B1623)]),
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
                            color: const Color(0xFFB8922A)),
                        SizedBox(height: compact ? 8 : 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('القرآن الكريم',
                              style: GoogleFonts.amiri(
                                  fontSize: compact ? 26 : 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                        ),
                        SizedBox(height: compact ? 4 : 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا',
                              style: GoogleFonts.amiri(
                                  fontSize: compact ? 14 : 16,
                                  color: const Color(0xFFB8922A),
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
                    'المصحف الشريف',
                    'قراءة مع المشايخ',
                    Icons.auto_stories,
                    const Color(0xFF2196F3),
                    '/quran-reader',
                    true),
                _buildQuranCard(
                    context,
                    'اختبار الحفظ',
                    'تسميع ذكي',
                    Icons.psychology,
                    const Color(0xFF9C27B0),
                    '/memorization',
                    true),
                _buildQuranCard(
                    context,
                    'الورد اليومي',
                    'متابعة الختم',
                    Icons.book_online,
                    const Color(0xFF4CAF50),
                    '/quran-tracker',
                    false),
                _buildQuranCard(context, 'التفسير', 'كتب التفسير',
                    Icons.translate, const Color(0xFFFF9800), '/tafsir', false),
                _buildQuranCard(
                    context,
                    'فضائل السور',
                    'أحاديث وفضل',
                    Icons.star_outline,
                    const Color(0xFFE91E63),
                    '/fadael',
                    false),
                _buildQuranCard(
                    context,
                    'أحكام التجويد',
                    'الإعراب والتجويد',
                    Icons.format_quote,
                    const Color(0xFF00BCD4),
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
                    style: GoogleFonts.amiri(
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
                        style: GoogleFonts.amiri(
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
                      child: Text('ابدأ الآن',
                          style: GoogleFonts.amiri(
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
