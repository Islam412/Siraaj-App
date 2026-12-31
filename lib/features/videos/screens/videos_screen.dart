import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content_providers.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/link_launcher.dart';
import '../data/video_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class VideosScreen extends ConsumerStatefulWidget {
  const VideosScreen({super.key});

  @override
  ConsumerState<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends ConsumerState<VideosScreen> {
  String _selectedCategory = 'الكل';

  Future<void> _openVideo(VideoItem video) async {
    final opened = await openExternalLink(video.url);
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.t(
            'تعذر فتح الفيديو — قد يحتاج اتصالاً بالإنترنت',
            'Could not open the video — it may need an internet connection')),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final allVideos = content.videos.map(VideoItem.fromMap).toList();
    final categories = <String>[
      'الكل',
      ...allVideos.map((v) => v.category).toSet(),
    ];
    if (!categories.contains(_selectedCategory)) _selectedCategory = 'الكل';
    final videos = _selectedCategory == 'الكل'
        ? allVideos
        : allVideos.where((v) => v.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: ResponsiveAppBarTitle(
          icon: Icons.ondemand_video_rounded,
          iconColor: AppColors.accent,
          title: 'الفيديوهات',
        ),
      ),
      body: Column(
        children: [
          if (allVideos.isNotEmpty)
            Container(
              width: double.infinity,
              color: AppColors.surface,
              child: Center(
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: Responsive.wideContentWidth),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      children: categories.map((category) {
                        final selected = category == _selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FilterChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              category == 'الكل'
                                  ? context.l10n.t('الكل', 'All')
                                  : category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.amiri(fontSize: 13.5),
                            ),
                            selected: selected,
                            onSelected: (_) =>
                                setState(() => _selectedCategory = category),
                            backgroundColor: AppColors.surfaceAlt,
                            selectedColor:
                                AppColors.accent.withValues(alpha: 0.22),
                            checkmarkColor: AppColors.accent,
                            side: BorderSide(color: AppColors.border),
                            labelStyle: AppText.amiri(
                              color: selected
                                  ? AppColors.accent
                                  : AppColors.text,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: videos.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        context.l10n.t(
                          'لا توجد فيديوهات مضافة بعد. يمكن للمشرف إضافتها من لوحة التحكم ← المحتوى ← الفيديوهات.',
                          'No videos added yet. An admin can add them from the dashboard → Content → Videos.',
                        ),
                        textAlign: TextAlign.center,
                        style: AppText.amiri(
                          fontSize: 16,
                          color: AppColors.muted,
                          height: 1.7,
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                          maxWidth: Responsive.wideContentWidth),
                      child: GridView.builder(
                        padding: EdgeInsets.fromLTRB(
                          Responsive.pagePadding(context),
                          14,
                          Responsive.pagePadding(context),
                          20,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 310,
                          mainAxisExtent: 245,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemCount: videos.length,
                        itemBuilder: (context, index) =>
                            _buildVideoCard(videos[index]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCard(VideoItem video) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openVideo(video),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.appBar, AppColors.primaryDark],
                        ),
                      ),
                      child: SizedBox.expand(),
                    ),
                    Icon(
                      Icons.play_circle_fill_rounded,
                      size: 58,
                      color: AppColors.accent,
                    ),
                    if (video.duration.isNotEmpty)
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            video.duration,
                            style: AppText.amiri(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          video.category,
                          style: AppText.amiri(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    if (video.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        video.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.amiri(
                          fontSize: 12,
                          color: AppColors.muted,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _openVideo(video),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: Text(
                          context.l10n.t('مشاهدة الفيديو', 'Watch video'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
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
