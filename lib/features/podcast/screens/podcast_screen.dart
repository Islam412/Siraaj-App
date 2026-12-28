import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/link_launcher.dart';
import '../data/podcast_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class PodcastScreen extends ConsumerStatefulWidget {
  const PodcastScreen({super.key});

  @override
  ConsumerState<PodcastScreen> createState() => _PodcastScreenState();
}

class _PodcastScreenState extends ConsumerState<PodcastScreen> {
  final AudioPlayer _player = AudioPlayer();
  PodcastEpisode? _current;
  bool _isPlaying = false;
  bool _loading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String _selectedCategory = 'الكل';

  @override
  void initState() {
    super.initState();
    _player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state == PlayerState.playing;
        if (state == PlayerState.playing) _loading = false;
      });
    });
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggleEpisode(PodcastEpisode episode) async {
    if (episode.type == MediaType.video ||
        episode.type == MediaType.link ||
        episode.mediaUrl.startsWith('http://') ||
        episode.mediaUrl.startsWith('https://')) {
      final opened = await openExternalLink(episode.mediaUrl);
      if (!mounted) return;
      if (!opened) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح الرابط — قد يحتاج اتصالاً بالإنترنت'),
            backgroundColor: AppColors.accent,
          ),
        );
      }
      return;
    }
    try {
      if (_current?.id == episode.id && _isPlaying) {
        await _player.pause();
        return;
      }
      if (_current?.id == episode.id && !_isPlaying) {
        await _player.resume();
        return;
      }
      setState(() {
        _current = episode;
        _loading = true;
        _position = Duration.zero;
        _duration = Duration.zero;
      });
      await _player.stop();
      await _player.play(
        episode.mediaUrl.startsWith('http')
            ? UrlSource(episode.mediaUrl)
            : AssetSource(episode.mediaUrl),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تشغيل التلاوة المحفوظة'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.background;
    final appBar = isDark ? AppColors.appBar : AppColors.primary;
    final gold = AppColors.accent;
    final content = ref.watch(contentProvider);
    final allEpisodes =
        content.podcasts.map(PodcastEpisode.fromMap).toList();
    final categories = [
      'الكل',
      ...allEpisodes.map((e) => e.category).toSet(),
    ];
    final episodes = _selectedCategory == 'الكل'
        ? allEpisodes
        : allEpisodes.where((e) => e.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: ResponsiveAppBarTitle(
          icon: Icons.podcasts_rounded,
          iconColor: AppColors.accentLight,
          title: 'البودكاست والتلاوات',
          fontSize: 21,
          iconSize: 23,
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
                        'تلاوات محفوظة داخل التطبيق — تعمل بالكامل بدون إنترنت',
                        style: AppText.amiri(
                            fontSize: 13,
                            color: isDark
                                ? Colors.white
                                : AppColors.muted),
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
                        label: Text(category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.amiri(fontSize: 13)),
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
                                : (isDark ? Colors.white24 : Colors.black12)),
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
                        16,
                      ),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisExtent: narrow ? 244 : 256,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: episodes.length,
                      itemBuilder: (context, index) {
                        final ep = episodes[index];
                        final isCurrent = _current?.id == ep.id;
                        final playing = isCurrent && _isPlaying;
                        return _buildCard(
                            context, ep, isCurrent, playing, isDark, gold);
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          if (_current != null && _current!.type == MediaType.audio)
            _buildPlayerBar(context, isDark, gold),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    PodcastEpisode ep,
    bool isCurrent,
    bool playing,
    bool isDark,
    Color gold,
  ) {
    final surface = isDark ? AppColors.surface : Colors.white;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCurrent
              ? gold
              : (isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppColors.border),
          width: isCurrent ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [AppColors.primaryDark, AppColors.primaryDark]
                            : [AppColors.surfaceAlt, AppColors.surfaceAlt],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Image.asset(
                    'assets/icons/podcast.png',
                    width: 68,
                    height: 68,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.podcasts_rounded, size: 54, color: gold),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      ep.type == MediaType.audio &&
                              !ep.mediaUrl.startsWith('http')
                          ? 'أوفلاين'
                          : ep.type == MediaType.video
                              ? 'فيديو'
                              : ep.type == MediaType.link
                                  ? 'رابط'
                                  : 'بث صوتي',
                      style: AppText.amiri(
                          fontSize: 10,
                          color: AppColors.text,
                          fontWeight: FontWeight.bold),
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
                  ep.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.amiri(
                      fontSize: 15, fontWeight: FontWeight.bold, color: text),
                ),
                const SizedBox(height: 3),
                Text(
                  '${ep.speaker} · ${ep.duration}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.amiri(fontSize: 11.5, color: muted),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _toggleEpisode(ep),
                    icon: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 18),
                    label: Text(
                      playing
                          ? 'إيقاف مؤقت'
                          : ep.type == MediaType.video
                              ? 'مشاهدة الفيديو'
                              : ep.type == MediaType.link
                                  ? 'فتح الرابط'
                                  : 'استمع',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                          fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isCurrent ? gold : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 9),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerBar(BuildContext context, bool isDark, Color gold) {
    final ep = _current!;
    final surface = isDark ? AppColors.surface : Colors.white;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final progress = _duration.inMilliseconds > 0
        ? (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: surface,
          border: Border(top: BorderSide(color: gold.withValues(alpha: 0.35))),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          Icon(Icons.graphic_eq_rounded, color: gold, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ep.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.amiri(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: text),
                          ),
                          Text(
                            '${_fmt(_position)} / ${_duration.inMilliseconds > 0 ? _fmt(_duration) : ep.duration}',
                            style:
                                AppText.amiri(fontSize: 11.5, color: muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _toggleEpisode(ep),
                      icon: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(
                              _isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: AppColors.primary,
                              size: 34),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: gold.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(gold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
