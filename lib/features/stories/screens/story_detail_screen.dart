import 'package:flutter/material.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/link_launcher.dart';
import '../data/stories_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class StoryDetailScreen extends StatefulWidget {
  final Story story;

  const StoryDetailScreen({super.key, required this.story});

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  bool _showText = true; // القصة تعمل بالقراءة أوفلاين

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          title: widget.story.title,
          fontSize: 19,
        ),
        centerTitle: true,
        actions: [
          if (widget.story.type == StoryType.both)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              color: AppColors.surface,
              onSelected: (value) {
                setState(() {
                  _showText = value == 'text';
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'video',
                  child: Row(
                    children: [
                      const Icon(Icons.play_circle, color: Colors.red),
                      const SizedBox(width: 8),
                      Text('مشاهدة الفيديو',
                          style: TextStyle(color: AppColors.text)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'text',
                  child: Row(
                    children: [
                      const Icon(Icons.menu_book, color: Colors.green),
                      const SizedBox(width: 8),
                      Text('قراءة القصة',
                          style: TextStyle(color: AppColors.text)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          // أزرار التبديل
          if (widget.story.type == StoryType.both)
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.surface,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _showText = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !_showText ? Colors.red : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_circle,
                                color: !_showText ? Colors.white : Colors.red),
                            const SizedBox(width: 8),
                            Text(
                              'فيديو',
                              style: AppText.amiri(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: !_showText ? Colors.white : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _showText = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _showText ? Colors.green : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.menu_book,
                                color: _showText ? Colors.white : Colors.green),
                            const SizedBox(width: 8),
                            Text(
                              'قراءة',
                              style: AppText.amiri(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: _showText ? Colors.white : Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // المحتوى
          Expanded(
            child: _showText && widget.story.type != StoryType.video
                ? _buildTextContent()
                : _buildVideoContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoContent() {
    return SingleChildScrollView(
      padding: Responsive.pageInsets(context, bottom: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الصورة المصغرة
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  height: Responsive.width(context) < 360 ? 140 : 180,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.appBar, AppColors.primaryDark],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    'assets/icons/stories.png',
                    width: 86,
                    height: 86,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.auto_stories,
                      size: 60,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // العنوان والوصف
              Text(
                widget.story.title,
                style: AppText.amiri(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 12),

              Text(
                widget.story.description,
                style: AppText.amiri(
                  fontSize: 16,
                  color: AppColors.muted,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: 20),

              // الوسوم
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.story.tags.map((tag) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tag,
                      style: AppText.amiri(
                        fontSize: 13,
                        color: AppColors.accent,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // زر المشاهدة
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openVideo(),
                  icon: const Icon(Icons.play_circle, size: 24),
                  label: Text(
                    'مشاهدة الفيديو',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.amiri(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextContent() {
    return SingleChildScrollView(
      padding: Responsive.pageInsets(context, bottom: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // نص القصة (مثال - يجب استبداله بالنص الحقيقي)
              Container(
                width: double.infinity,
                padding: Responsive.isCompact(context)
                    ? const EdgeInsets.all(14)
                    : const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppColors.accent.withOpacity(0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.story.title,
                      style: AppText.amiri(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _storyBody,
                      style: AppText.amiri(
                        fontSize: 16,
                        color: AppColors.text,
                        height: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // زر الفيديو أيضاً
              if (widget.story.type == StoryType.both)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openVideo(),
                    icon: const Icon(Icons.play_circle, size: 20),
                    label: Text(
                      'أو شاهد الفيديو',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String get _storyBody {
    final text = (widget.story.textContent ?? '').trim();
    if (text.isEmpty || RegExp(r'^text_').hasMatch(text)) {
      return widget.story.description;
    }
    return '${widget.story.description}\n\n$text';
  }

  Future<void> _openVideo() async {
    if (!mounted) return;
    final url = (widget.story.videoUrl ?? '').trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('لا يوجد رابط فيديو لهذه القصة.'),
          backgroundColor: AppColors.accent,
        ),
      );
      return;
    }
    final opened = await openExternalLink(url);
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'تعذر فتح الفيديو — قد يحتاج اتصالاً بالإنترنت. القصة متاحة للقراءة بدون إنترنت.'),
        backgroundColor: AppColors.accent,
      ),
    );
  }
}
