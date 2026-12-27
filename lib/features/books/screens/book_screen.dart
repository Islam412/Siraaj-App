import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/link_launcher.dart';
import '../data/book_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class BookScreen extends ConsumerStatefulWidget {
  const BookScreen({super.key});

  @override
  ConsumerState<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends ConsumerState<BookScreen> {
  BookCategory _selectedCategory = BookCategory.tafsir;

  Color _categoryColor(BookCategory category) {
    switch (category) {
      case BookCategory.tafsir:
        return AppColors.success;
      case BookCategory.aqeedah:
        return AppColors.primary;
      case BookCategory.faith:
        return AppColors.primaryLight;
      case BookCategory.qiyamah:
        return AppColors.warning;
      case BookCategory.children:
        return AppColors.danger;
      case BookCategory.hadith:
        return AppColors.accentDark;
      case BookCategory.general:
        return AppColors.muted;
    }
  }

  void _openBook(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookReaderScreen(book: book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.background;
    final appBar = isDark ? AppColors.appBar : AppColors.primary;
    final gold = AppColors.accent;
    final categories = BookCategory.values;
    final content = ref.watch(contentProvider);
    final books = content.books
        .map(Book.fromMap)
        .where((b) => b.category == _selectedCategory)
        .toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: ResponsiveAppBarTitle(
          icon: Icons.auto_stories_rounded,
          iconColor: AppColors.accentLight,
          title: 'المكتبة',
        ),
      ),
      body: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: Responsive.wideContentWidth),
              child: Container(
                width: double.infinity,
                margin: EdgeInsets.fromLTRB(Responsive.pagePadding(context), 12,
                    Responsive.pagePadding(context), 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: gold.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.offline_pin_rounded, color: gold, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'مكتبة تعمل بالكامل بدون إنترنت — تصفح الكتب وتعرّف على محتواها.',
                        style: AppText.amiri(
                          fontSize: 13,
                          color:
                              isDark ? Colors.white : AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: Responsive.wideContentWidth),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: categories.map((category) {
                    final selected = category == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        label: Text(
                          BookData.getCategoryName(category),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(fontSize: 13),
                        ),
                        selected: selected,
                        selectedColor: gold,
                        labelStyle: AppText.amiri(
                          fontSize: 13,
                          color: selected
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                        backgroundColor:
                            isDark ? AppColors.surface : Colors.white,
                        side: BorderSide(
                          color: selected
                              ? gold
                              : (isDark ? Colors.white24 : Colors.black12),
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Responsive.wideContentWidth),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final narrow = constraints.maxWidth < 380;
                    final spacing = narrow ? 10.0 : 12.0;
                    return GridView.builder(
                      padding: EdgeInsets.fromLTRB(
                        Responsive.pagePadding(context),
                        6,
                        Responsive.pagePadding(context),
                        20,
                      ),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 240,
                        mainAxisExtent: narrow
                            ? 236
                            : (constraints.maxWidth < 600 ? 258 : 280),
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: books.length,
                      itemBuilder: (context, index) =>
                          _buildBookCard(context, books[index], isDark),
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

  Widget _buildBookCard(BuildContext context, Book book, bool isDark) {
    final surface = isDark ? AppColors.surface : Colors.white;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final color = _categoryColor(book.category);
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openBook(book),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        color.withValues(alpha: isDark ? 0.55 : 0.85),
                        color.withValues(alpha: isDark ? 0.25 : 0.55),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/icons/books.png',
                          width: 64,
                          height: 64,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.menu_book_rounded,
                              size: 52,
                              color: Colors.white),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            BookData.getCategoryName(book.category),
                            style: AppText.amiri(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.author} · ${book.pages} صفحة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(fontSize: 11.5, color: muted),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.3 : 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'عرض الكتاب أوفلاين',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.amiri(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : color,
                        ),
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
  }
}

class BookReaderScreen extends StatelessWidget {
  final Book book;

  const BookReaderScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.background;
    final surface = isDark ? AppColors.surface : Colors.white;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final gold = AppColors.accent;
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.appBar : AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          book.title,
          maxLines: 1,
          style: AppText.amiri(fontSize: 18, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: Responsive.pageInsets(context, bottom: 20),
            children: [
              Container(
                height: Responsive.width(context) < 360 ? 120 : 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.appBar, AppColors.primaryDark],
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icons/books.png',
                    width: 76,
                    height: 76,
                    errorBuilder: (_, __, ___) => Icon(
                        Icons.menu_book_rounded, size: 58, color: gold),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: AppText.amiri(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: AppText.amiri(
                          fontSize: 15,
                          color: gold,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip(BookData.getCategoryName(book.category), gold,
                            isDark),
                        _chip('${book.pages} صفحة', AppColors.primary,
                            isDark),
                        _chip('يعمل بدون إنترنت', Colors.green, isDark),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      book.description,
                      style: AppText.amiri(
                          fontSize: 15.5, color: text, height: 1.8),
                    ),
                    if (book.pdfUrl.trim().isNotEmpty ||
                        book.downloadUrl.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (book.pdfUrl.trim().isNotEmpty)
                            ElevatedButton.icon(
                              onPressed: () => _openBookLink(
                                context,
                                book.pdfUrl,
                                label: 'فتح الكتاب',
                              ),
                              icon: const Icon(Icons.menu_book_rounded,
                                  size: 18),
                              label: const Text('قراءة الكتاب'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          if (book.downloadUrl.trim().isNotEmpty)
                            OutlinedButton.icon(
                              onPressed: () => _openBookLink(
                                context,
                                book.downloadUrl,
                                label: 'تحميل الكتاب',
                              ),
                              icon: const Icon(Icons.download_rounded,
                                  size: 18),
                              label: const Text('تحميل'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: gold,
                                side: BorderSide(color: gold),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: isDark ? 0.16 : 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline_rounded, color: gold, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'تفاصيل الكتاب محفوظة على الجهاز وتظهر بدون إنترنت. '
                              'روابط القراءة والتحميل يمكن أن تحتاج اتصالاً بالإنترنت.',
                              style: AppText.amiri(
                                  fontSize: 12.5, color: muted, height: 1.6),
                            ),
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
      ),
    );
  }

  Future<void> _openBookLink(
    BuildContext context,
    String url, {
    required String label,
  }) async {
    final opened = await openExternalLink(url);
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تعذر فتح رابط $label — قد تحتاج اتصالاً بالإنترنت'),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  Widget _chip(String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.24 : 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: AppText.amiri(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : color,
        ),
      ),
    );
  }
}
