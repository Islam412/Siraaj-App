import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../data/dua_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class DuaScreen extends ConsumerStatefulWidget {
  const DuaScreen({super.key});

  @override
  ConsumerState<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends ConsumerState<DuaScreen> {
  String _selectedCategory = 'الكل';
  String _searchQuery = '';

  List<Map<String, String>> _sourceMaps(ContentState content) =>
      content.loaded ? content.duas : duaDefaultMaps();

  List<String> _categoriesFor(List<Map<String, String>> maps) {
    final list = <String>['الكل'];
    for (final m in maps) {
      final c = (m['category'] ?? '').trim();
      if (c.isNotEmpty && !list.contains(c)) list.add(c);
    }
    if (list.length == 1) return DuaData.getCategories();
    return list;
  }

  String _categoryIcon(List<Map<String, String>> maps, String category) {
    for (final m in maps) {
      if ((m['category'] ?? '') == category && (m['icon'] ?? '').isNotEmpty) {
        return m['icon']!;
      }
    }
    return DuaData.getCategoryIcon(DuaData.getCategoryFromString(category));
  }

  Dua _toDua(Map<String, String> m) {
    final prophet = (m['prophetName'] ?? '').trim();
    return Dua(
      id: m['id'] ?? '',
      title: m['title'] ?? '',
      text: m['text'] ?? '',
      virtue: m['virtue'] ?? '',
      category: DuaData.getCategoryFromString(m['category'] ?? ''),
      source: m['source'] ?? '',
      repeatCount: int.tryParse(m['repeatCount'] ?? '1') ?? 1,
      prophetName: prophet.isEmpty ? null : prophet,
    );
  }

  List<Dua> _getFilteredDuas(
    List<Map<String, String>> maps,
    String selectedCategory,
  ) {
    Iterable<Map<String, String>> filtered = maps;
    if (selectedCategory != 'الكل') {
      filtered =
          maps.where((m) => (m['category'] ?? '').trim() == selectedCategory);
    }
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((m) {
        return (m['title'] ?? '').contains(_searchQuery) ||
            (m['text'] ?? '').contains(_searchQuery) ||
            (m['virtue'] ?? '').contains(_searchQuery);
      });
    }
    return filtered.map(_toDua).toList();
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final maps = _sourceMaps(content);
    final categories = _categoriesFor(maps);
    final selectedCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'الكل';
    final duas = _getFilteredDuas(maps, selectedCategory);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.handshake,
          iconColor: AppColors.accent,
          title: 'الأدعية المختارة',
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: Responsive.pageInsets(context, top: 12, bottom: 4),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  style: AppText.amiri(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن دعاء...',
                    hintStyle: AppText.amiri(color: Colors.white54),
                    prefixIcon:
                        Icon(Icons.search, color: AppColors.accent),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // شريط التصنيفات
          Container(
            width: double.infinity,
            color: AppColors.surface,
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Responsive.wideContentWidth),
                child: SizedBox(
                  height: 54,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = category == selectedCategory;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategory = category),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.accent
                                  : AppColors.appBar,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accent
                                    : Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (category != 'الكل')
                                  Text(
                                    _categoryIcon(maps, category),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                if (category != 'الكل')
                                  const SizedBox(width: 4),
                                Text(
                                  category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.amiri(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // قائمة الأدعية
          Expanded(
            child: duas.isEmpty
                ? Center(
                    child: Padding(
                      padding: Responsive.pageInsets(context),
                      child: Text(
                        'لا توجد أدعية',
                        textAlign: TextAlign.center,
                        style: AppText.amiri(
                            fontSize: 18, color: Colors.white54),
                      ),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: ListView.builder(
                        padding:
                            Responsive.pageInsets(context, top: 12, bottom: 20),
                        itemCount: duas.length,
                        itemBuilder: (context, index) {
                          final dua = duas[index];
                          return _buildDuaCard(dua);
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDuaCard(Dua dua) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.appBar],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.accent.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان والمصدر
            Row(
              children: [
                Expanded(
                  child: Text(
                    dua.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.amiri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                if (dua.repeatCount > 1)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '×${dua.repeatCount}',
                      style: AppText.amiri(
                        fontSize: 12,
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // نص الدعاء
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Text(
                dua.text,
                style: AppText.amiri(
                  fontSize: 20,
                  color: Colors.white,
                  height: 2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),

            // الفضل والمصدر
            Row(
              children: [
                Icon(Icons.info_outline,
                    color: AppColors.accent, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dua.virtue,
                    style: AppText.amiri(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.book, color: Colors.white54, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dua.source,
                    style: AppText.amiri(
                      fontSize: 12,
                      color: Colors.white54,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // أزرار النسخ والمشاركة
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _copyDua(dua),
                    icon: const Icon(Icons.copy, size: 18),
                    label: Text(
                      'نسخ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _shareDua(dua),
                    icon: const Icon(Icons.share, size: 18),
                    label: Text(
                      'مشاركة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _copyDua(Dua dua) {
    final text =
        '${dua.title}\n\n${dua.text}\n\n${dua.virtue}\n\n${dua.source}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ الدعاء', style: AppText.amiri()),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareDua(Dua dua) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ الدعاء للمشاركة', style: AppText.amiri()),
        backgroundColor: AppColors.accent,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
