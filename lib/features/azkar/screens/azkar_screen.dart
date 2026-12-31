import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/content/content_providers.dart';
import '../data/azkar_data.dart';
import '../widgets/azkar_list_widget.dart';
import '../../../core/ui/appearance_providers.dart';
import '../../../../core/l10n/app_l10n.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class AzkarScreen extends ConsumerStatefulWidget {
  const AzkarScreen({super.key});

  @override
  ConsumerState<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends ConsumerState<AzkarScreen> {
  int _selectedIndex = 0;

  void _handleAllCompleted(int totalCount) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.l10n.t('تم إكمال جميع الأذكار! بارك الله فيك',
              'All Azkar completed! May Allah bless you'),
          style: AppText.amiri(fontSize: 16),
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = ref.watch(contentProvider);
    final categories = _allCategories(content);
    final selected = _selectedIndex >= categories.length ? 0 : _selectedIndex;
    final bgColor = AppColors.scaffoldColor;
    final appBarColor =
        isDark ? AppColors.appBar : AppColors.primary;
    final sidebarColor = AppColors.surface;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: Text(
          context.l10n.t('أذكار اليوم', 'Daily Azkar'),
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
          final content = AzkarListWidget(
            key: ValueKey('${categories[selected].name}_$selected'),
            category: categories[selected],
            onAllCompleted: _handleAllCompleted,
          );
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
                width: 280,
                child: _buildSidebar(
                    context, isDark, sidebarColor, categories, selected),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: content,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<AzkarCategory> _allCategories(ContentState content) {
    if (!content.loaded) return AzkarData.categories;
    final specs = <String, Map<String, String>>{};
    final order = <String>[];
    for (final c in content.azkarCategories) {
      final name = (c['name'] ?? '').trim();
      if (name.isEmpty || specs.containsKey(name)) continue;
      specs[name] = c;
      order.add(name);
    }
    for (final z in content.azkarLibrary) {
      final name = (z['category'] ?? '').trim().isEmpty
          ? 'أذكار عامة'
          : z['category']!.trim();
      if (!specs.containsKey(name)) {
        specs[name] = {'name': name, 'icon': '📿'};
        order.add(name);
      }
    }
    final grouped = <String, List<Map<String, dynamic>>>{
      for (final name in order) name: <Map<String, dynamic>>[],
    };
    for (final z in content.azkarLibrary) {
      final name = (z['category'] ?? '').trim().isEmpty
          ? 'أذكار عامة'
          : z['category']!.trim();
      final virtue = (z['virtue'] ?? '').trim();
      grouped[name]!.add({
        'text': z['text'] ?? '',
        'arabic': z['arabic'] ?? '',
        'count': int.tryParse(z['count'] ?? '1') ?? 1,
        'virtue': virtue.isEmpty ? null : virtue,
      });
    }
    final list = <AzkarCategory>[];
    for (final name in order) {
      final spec = specs[name]!;
      list.add(AzkarCategory(
        name: name,
        icon: spec['icon'] ?? '📿',
        azkar: grouped[name]!,
      ));
    }
    if (content.azkar.isNotEmpty) {
      final custom = <Map<String, dynamic>>[];
      for (final z in content.azkar) {
        custom.add({
          'text': z['text'] ?? '',
          'arabic': z['arabic'] ?? '',
          'count': int.tryParse(z['count'] ?? '1') ?? 1,
          'virtue': (z['virtue'] ?? '').trim().isEmpty ? null : z['virtue'],
        });
      }
      list.add(AzkarCategory(
        name: 'أذكار مضافة',
        icon: '✨',
        azkar: custom,
      ));
    }
    return list;
  }

  Widget _buildCategoryBar(
    BuildContext context,
    bool isDark,
    Color sidebarColor,
    List<AzkarCategory> categories,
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
            final gold = AppColors.accent;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Material(
                color: isSelected
                    ? (isDark
                        ? AppColors.primary
                        : gold.withValues(alpha: 0.16))
                    : Colors.transparent,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: isSelected
                        ? (isDark ? gold : gold)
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
                        Text(category.icon,
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(
                          category.name,
                          style: AppText.amiri(
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? (isDark ? Colors.white : gold)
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
    List<AzkarCategory> categories,
    int selectedIndex,
  ) {
    final muted = AppColors.muted;
    return Container(
      color: sidebarColor,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = index == selectedIndex;
          final gold = AppColors.accent;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Material(
              color: isSelected
                  ? (isDark
                      ? AppColors.primary.withValues(alpha: 0.85)
                      : gold.withValues(alpha: 0.14))
                  : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected
                      ? gold.withValues(alpha: 0.8)
                      : Colors.transparent,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selectedIndex = index),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  child: Row(
                    children: [
                      Text(category.icon, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          category.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(
                            fontSize: 16,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? (isDark ? Colors.white : gold)
                                : muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
