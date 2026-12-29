import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../data/stories_data.dart';
import 'story_detail_screen.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class StoriesScreen extends ConsumerStatefulWidget {
  const StoriesScreen({super.key});

  @override
  ConsumerState<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends ConsumerState<StoriesScreen> {
  String _selectedCategory = 'الكل';

  List<Story> _getFilteredStories(List<Story> all) {
    if (_selectedCategory == 'الكل') return all;
    final category = StoriesData.getCategoryFromString(_selectedCategory);
    return all.where((s) => s.category == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categories = StoriesData.getCategories();
    final content = ref.watch(contentProvider);
    final allStories = content.stories.map(Story.fromMap).toList();
    final stories = _getFilteredStories(allStories);

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.auto_stories,
          iconColor: AppColors.accent,
          title: 'قصص الأنبياء والأبطال',
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // شريط التصنيفات
          Container(
            width: double.infinity,
            color: AppColors.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: categories.map((category) {
                  final isSelected = category == _selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCategory = category),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 9),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.border,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected ? Colors.white : AppColors.text,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // شبكة القصص
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Responsive.wideContentWidth),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final narrow = constraints.maxWidth < 380;
                    final spacing = narrow ? 10.0 : 15.0;
                    return GridView.builder(
                      padding: EdgeInsets.fromLTRB(
                        Responsive.pagePadding(context),
                        14,
                        Responsive.pagePadding(context),
                        20,
                      ),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisExtent: narrow ? 300 : 310,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: stories.length,
                      itemBuilder: (context, index) {
                        final story = stories[index];
                        return _buildStoryCard(story);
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

  Widget _buildStoryCard(Story story) {
    return GestureDetector(
      onTap: () => _openStoryDetails(story),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.accent.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصورة
            Expanded(
              flex: 5,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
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
                    // نوع المحتوى
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: story.type == StoryType.video
                              ? Colors.red
                              : (story.type == StoryType.both
                                  ? AppColors.accent
                                  : Colors.green),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              story.type == StoryType.video
                                  ? Icons.play_circle
                                  : (story.type == StoryType.both
                                      ? Icons.play_circle
                                      : Icons.menu_book),
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              story.type == StoryType.video
                                  ? 'فيديو'
                                  : (story.type == StoryType.both
                                      ? 'فيديو + قراءة'
                                      : 'قراءة'),
                              style: AppText.amiri(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // المدة
                    Positioned(
                      bottom: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time,
                                color: Colors.white, size: 12),
                            const SizedBox(width: 4),
                            Text(
                              story.duration,
                              style: AppText.amiri(
                                fontSize: 11,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // المعلومات
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        story.title,
                        style: AppText.amiri(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        story.description,
                        style: AppText.amiri(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      // الوسوم
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: story.tags.take(2).map((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              tag,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.amiri(
                                fontSize: 10,
                                color: AppColors.accent,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openStoryDetails(Story story) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoryDetailScreen(story: story),
      ),
    );
  }
}
