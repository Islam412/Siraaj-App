import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/content/content_providers.dart';
import '../data/hadith_data.dart';
import '../../../core/ui/appearance_providers.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class HadithScreen extends ConsumerStatefulWidget {
  const HadithScreen({super.key});

  @override
  ConsumerState<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends ConsumerState<HadithScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = AppColors.scaffoldColor;
    final appBarColor =
        isDark ? AppColors.appBar : AppColors.primary;
    final sidebarColor = AppColors.surface;
    final content = ref.watch(contentProvider);
    final categories = _allCategories(content);
    final selected = _selectedIndex >= categories.length ? 0 : _selectedIndex;
    final category = categories[selected];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.l10n.t('الأحاديث النبوية', 'Prophetic Hadiths'),
          maxLines: 1,
          style: AppText.amiri(fontSize: 22, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: AppColors.accentLight,
            ),
            tooltip: isDark
                ? context.l10n.t('الوضع الفاتح', 'Light mode')
                : context.l10n.t('الوضع الداكن', 'Dark mode'),
            onPressed: () => ref.read(userUiPrefsProvider.notifier).toggleTheme(),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 760;
          final content = _buildHadithList(context, isDark, category);
          if (isMobile) {
            return Column(
              children: [
                _buildCategoryBar(
                    context, isDark, sidebarColor, categories, selected),
                Expanded(child: content),
              ],
            );
          }
          return Row(
            children: [
              SizedBox(
                width: 300,
                child: _buildSidebar(context, isDark, sidebarColor, appBarColor,
                    categories, selected),
              ),
              Expanded(child: content),
            ],
          );
        },
      ),
    );
  }

  List<HadithCategory> _allCategories(ContentState content) {
    if (!content.loaded) return HadithData.categories;
    final categorySpecs = <String, Map<String, String>>{};
    final order = <String>[];
    for (final c in content.hadithCategories) {
      final name = (c['name'] ?? '').trim();
      if (name.isEmpty || categorySpecs.containsKey(name)) continue;
      categorySpecs[name] = c;
      order.add(name);
    }
    for (final h in content.hadithLibrary) {
      final name = (h['category'] ?? '').trim().isEmpty
          ? 'أحاديث عامة'
          : h['category']!.trim();
      if (!categorySpecs.containsKey(name)) {
        categorySpecs[name] = {
          'name': name,
          'icon': '📖',
          'color': '0xFF1565A8',
        };
        order.add(name);
      }
    }
    final grouped = <String, List<Map<String, dynamic>>>{
      for (final name in order) name: <Map<String, dynamic>>[],
    };
    for (final h in content.hadithLibrary) {
      final name = (h['category'] ?? '').trim().isEmpty
          ? 'أحاديث عامة'
          : h['category']!.trim();
      final title = (h['title'] ?? '').trim();
      final body = (h['text'] ?? '').trim();
      grouped[name]!.add({
        'number': int.tryParse(h['number'] ?? '') ?? (grouped[name]!.length + 1),
        'text': title.isEmpty ? body : '$title\n$body',
        'narrator': h['narrator'] ?? '',
        'source': (h['source'] ?? '').trim().isEmpty
            ? 'متفق عليه'
            : h['source']!,
      });
    }
    final list = <HadithCategory>[];
    for (final name in order) {
      final spec = categorySpecs[name]!;
      list.add(HadithCategory(
        name: name,
        icon: spec['icon'] ?? '📖',
        color: _normalizeHexColor(spec['color']),
        hadiths: grouped[name]!,
      ));
    }
    if (content.hadiths.isNotEmpty) {
      final custom = <Map<String, dynamic>>[];
      for (var i = 0; i < content.hadiths.length; i++) {
        final h = content.hadiths[i];
        final title = (h['title'] ?? '').trim();
        final body = (h['text'] ?? '').trim();
        custom.add({
          'number': i + 1,
          'text': title.isEmpty ? body : '$title\n$body',
          'narrator': h['narrator'] ?? '',
          'source':
              (h['source'] ?? '').trim().isEmpty ? 'متفق عليه' : h['source']!,
        });
      }
      list.add(HadithCategory(
        name: 'أحاديث مضافة',
        icon: '✨',
        color: '0xFF1565A8',
        hadiths: custom,
      ));
    }
    return list;
  }

  Widget _buildCategoryBar(
    BuildContext context,
    bool isDark,
    Color sidebarColor,
    List<HadithCategory> categories,
    int selectedIndex,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: sidebarColor,
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : AppColors.border,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: List.generate(categories.length, (index) {
            final category = categories[index];
            final isSelected = index == selectedIndex;
            final color = _parseHexColor(category.color);
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Material(
                color: isSelected
                    ? color.withValues(alpha: isDark ? 0.28 : 0.14)
                    : Colors.transparent,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: isSelected
                        ? color
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.14)
                            : AppColors.border),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => setState(() => _selectedIndex = index),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (category.icon.isNotEmpty) ...[
                          Text(category.icon,
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          category.name,
                          style: AppText.amiri(
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? (isDark ? Colors.white : color)
                                : (isDark
                                    ? Colors.white70
                                    : AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    bool isDark,
    Color sidebarColor,
    Color appBarColor,
    List<HadithCategory> categories,
    int selectedIndex,
  ) {
    final textColor = AppColors.text;
    final muted = AppColors.muted;

    return Container(
      color: sidebarColor,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [appBarColor, appBarColor.withValues(alpha: 0.72)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                const Icon(Icons.library_books, size: 42, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  context.l10n.t('مكتبة الأحاديث', 'Hadith Library'),
                  style: AppText.amiri(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = index == selectedIndex;
                final color = _parseHexColor(category.color);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Material(
                    color: isSelected
                        ? color.withValues(alpha: isDark ? 0.24 : 0.13)
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isSelected ? color : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _selectedIndex = index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: color),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                category.icon.isNotEmpty ? category.icon : '📖',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.amiri(
                                      fontSize: 15,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      color: isSelected ? textColor : muted,
                                    ),
                                  ),
                                  Text(
                                    context.l10n.t(
                                        '${category.hadiths.length} حديث',
                                        '${category.hadiths.length} hadiths'),
                                    style: AppText.amiri(
                                        fontSize: 11, color: muted),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(Icons.arrow_back, size: 18, color: color),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: muted, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.t('جميع الأحاديث صحيحة', 'All hadiths are authentic'),
                    style: AppText.amiri(fontSize: 12, color: muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHadithList(
      BuildContext context, bool isDark, HadithCategory category) {
    final cardColor = AppColors.surface;
    final textColor = AppColors.text;
    final categoryColor = _parseHexColor(category.color);
    final compact = MediaQuery.sizeOf(context).width < 420;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView.builder(
          padding: EdgeInsets.all(compact ? 12 : 20),
          itemCount: category.hadiths.length,
          itemBuilder: (context, index) {
            final hadith = category.hadiths[index];
            final sourceColor = _getSourceColor(hadith['source'] as String);

            return Container(
              margin: EdgeInsets.only(bottom: compact ? 14 : 20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: categoryColor.withValues(alpha: 0.35), width: 1.3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(compact ? 14 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: categoryColor,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.bookmark,
                                  size: 15, color: Colors.white),
                              const SizedBox(width: 5),
                              Text(
                                context.l10n.t(
                                    'حديث ${hadith['number']}',
                                    'Hadith ${hadith['number']}'),
                                style: AppText.amiri(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: sourceColor.withValues(
                                alpha: isDark ? 0.18 : 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: sourceColor.withValues(alpha: 0.8)),
                          ),
                          child: Text(
                            hadith['source'] as String,
                            style: AppText.amiri(
                              fontSize: 12,
                              color: isDark
                                  ? sourceColor.withValues(alpha: 0.95)
                                  : sourceColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: EdgeInsets.all(compact ? 14 : 18),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        hadith['text'] as String,
                        style: AppText.amiri(
                          fontSize: compact ? 19 : 22,
                          color: textColor,
                          height: 2.05,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(
                            alpha: isDark ? 0.16 : 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: categoryColor.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: categoryColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.person_outline,
                                color: categoryColor, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.t('الراوي', 'Narrator'),
                                  style: AppText.amiri(
                                    fontSize: 11,
                                    color: categoryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  hadith['narrator'] as String,
                                  style: AppText.amiri(
                                      fontSize: 14, color: textColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getSourceColor(String source) {
    if (source.contains('متفق')) return AppColors.success;
    if (source.contains('البخاري')) return AppColors.primary;
    if (source.contains('مسلم')) return AppColors.success;
    return AppColors.accent;
  }
}

String _normalizeHexColor(String? value) {
  final raw = (value ?? '').trim();
  if (raw.isEmpty) return '0xFF1565A8';
  try {
    int.parse(raw);
    return raw.startsWith('0x') || raw.startsWith('0X') ? raw : '0xFF$raw';
  } catch (_) {
    return '0xFF1565A8';
  }
}

Color _parseHexColor(String? value) {
  final normalized = _normalizeHexColor(value);
  return Color(int.parse(normalized));
}
