import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/responsive/responsive.dart';
import '../data/asma_allah_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class AsmaAllahScreen extends ConsumerStatefulWidget {
  const AsmaAllahScreen({super.key});

  @override
  ConsumerState<AsmaAllahScreen> createState() => _AsmaAllahScreenState();
}

class _AsmaAllahScreenState extends ConsumerState<AsmaAllahScreen> {
  String _searchQuery = '';

  List<AsmaAllah> _names(ContentState content) {
    final maps = content.loaded ? content.asmaAllah : asmaAllahDefaultMaps();
    final list = <AsmaAllah>[];
    for (var i = 0; i < maps.length; i++) {
      final m = maps[i];
      final name = (m['name'] ?? '').trim();
      if (name.isEmpty) continue;
      list.add(AsmaAllah(
        number: int.tryParse(m['number'] ?? '') ?? i + 1,
        name: name,
        meaning: (m['meaning'] ?? '').trim(),
      ));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final allNames = _names(content);
    final query = _searchQuery;
    final filteredNames = query.isEmpty
        ? allNames
        : allNames
            .where((a) => a.name.contains(query) || a.meaning.contains(query))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.star,
          iconColor: AppColors.accent,
          title: 'أسماء الله الحسنى',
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
                  style: AppText.amiri(color: AppColors.text),
                  decoration: InputDecoration(
                    hintText: context.l10n.t(
                      'ابحث عن اسم أو معنى...', 'Search a name or meaning...'),
                    hintStyle: AppText.amiri(color: AppColors.muted),
                    prefixIcon:
                        Icon(Icons.search, color: AppColors.accent),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
          ),

          // شبكة الأسماء
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Responsive.wideContentWidth),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final spacing = constraints.maxWidth < 360 ? 10.0 : 15.0;
                    return GridView.builder(
                      padding:
                          Responsive.pageInsets(context, top: 12, bottom: 16),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 240,
                        mainAxisExtent: constraints.maxWidth < 360 ? 112 : 126,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: filteredNames.length,
                      itemBuilder: (context, index) {
                        final asma = filteredNames[index];
                        return _buildAsmaCard(asma);
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAsmaCard(AsmaAllah asma) {
    return GestureDetector(
      onTap: () => _showDetails(asma),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surface, AppColors.surfaceAlt],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.accent.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(AppColors.isDark ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // الرقم
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _toArabicNumbers(asma.number),
                      style: AppText.amiri(
                        fontSize: 14,
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // الاسم
                  Text(
                    asma.name,
                    maxLines: 1,
                    style: AppText.amiri(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Icon(Icons.remove, color: AppColors.accent, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDetails(AsmaAllah asma) {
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
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                asma.name,
                style: AppText.amiri(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.t(
                'الرقم ${_toArabicNumbers(asma.number)} من أسماء الله الحسنى',
                'Name ${asma.number} of the 99 Names of Allah',
              ),
              textAlign: TextAlign.center,
              style: AppText.amiri(
                fontSize: 16,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppColors.accent.withOpacity(0.45)),
              ),
              child: Text(
                asma.meaning,
                style: AppText.amiri(
                  fontSize: 20,
                  color: AppColors.text,
                  height: 1.8,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _toArabicNumbers(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String res = number.toString();
    for (int i = 0; i < english.length; i++) {
      res = res.replaceAll(english[i], arabic[i]);
    }
    return res;
  }
}
