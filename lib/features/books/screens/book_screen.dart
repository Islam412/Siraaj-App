import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/responsive/responsive.dart';
import '../data/book_data.dart';

class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  BookCategory _selectedCategory = BookCategory.tafsir;

  Color _categoryColor(BookCategory category) {
    switch (category) {
      case BookCategory.tafsir:
        return const Color(0xFF2E7D32);
      case BookCategory.aqeedah:
        return const Color(0xFF1565A8);
      case BookCategory.faith:
        return const Color(0xFF7B1FA2);
      case BookCategory.qiyamah:
        return const Color(0xFFE38B00);
      case BookCategory.children:
        return const Color(0xFFD81B60);
      case BookCategory.hadith:
        return const Color(0xFF6D4C41);
      case BookCategory.general:
        return const Color(0xFF546E7A);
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
    final bg = isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8);
    final appBar = isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8);
    const gold = Color(0xFFB8922A);
    final categories = BookCategory.values;
    final books = BookData.getBooksByCategory(_selectedCategory);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const ResponsiveAppBarTitle(
          icon: Icons.auto_stories_rounded,
          iconColor: Color(0xFFD4AC4E),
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
                    const Icon(Icons.offline_pin_rounded,
                        color: gold, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'مكتبة تعمل بالكامل بدون إنترنت — تصفح الكتب وتعرّف على محتواها.',
                        style: GoogleFonts.amiri(
                          fontSize: 13,
                          color:
                              isDark ? Colors.white : const Color(0xFF333333),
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
                          style: GoogleFonts.amiri(fontSize: 13),
                        ),
                        selected: selected,
                        selectedColor: gold,
                        labelStyle: GoogleFonts.amiri(
                          fontSize: 13,
                          color: selected
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                        backgroundColor:
                            isDark ? const Color(0xFF132033) : Colors.white,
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
    final surface = isDark ? const Color(0xFF132033) : Colors.white;
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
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
                  : const Color(0xFFE1E7EF),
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
                            style: GoogleFonts.amiri(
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
                      style: GoogleFonts.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${book.author} · ${book.pages} صفحة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.amiri(fontSize: 11.5, color: muted),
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
                        style: GoogleFonts.amiri(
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
    final bg = isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8);
    final surface = isDark ? const Color(0xFF132033) : Colors.white;
    final text = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final muted = isDark ? Colors.white70 : const Color(0xFF555555);
    const gold = Color(0xFFB8922A);
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor:
            isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          book.title,
          maxLines: 1,
          style: GoogleFonts.amiri(fontSize: 18, fontWeight: FontWeight.bold),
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
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E3A5F), Color(0xFF0E2A3F)],
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    'assets/icons/books.png',
                    width: 76,
                    height: 76,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.menu_book_rounded,
                        size: 58,
                        color: gold),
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
                        : const Color(0xFFE1E7EF),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: GoogleFonts.amiri(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: text),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: GoogleFonts.amiri(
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
                        _chip('${book.pages} صفحة', const Color(0xFF1565A8),
                            isDark),
                        _chip('يعمل بدون إنترنت', Colors.green, isDark),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      book.description,
                      style: GoogleFonts.amiri(
                          fontSize: 15.5, color: text, height: 1.8),
                    ),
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
                          const Icon(Icons.info_outline_rounded,
                              color: gold, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'هذه الصفحة تعمل بالكامل بدون إنترنت وتعرض بيانات الكتاب ووصفه. '
                              'محتوى الكتب الكاملة يمكن إضافته لاحقاً إلى مجلد assets/data داخل التطبيق.',
                              style: GoogleFonts.amiri(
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
        style: GoogleFonts.amiri(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : color,
        ),
      ),
    );
  }
}
