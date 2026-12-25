import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/responsive/responsive.dart';
import '../data/lecture_data.dart';

class LectureScreen extends StatefulWidget {
  const LectureScreen({super.key});

  @override
  State<LectureScreen> createState() => _LectureScreenState();
}

class _LectureScreenState extends State<LectureScreen> {
  final AudioPlayer _player = AudioPlayer();
  Lecture? _current;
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

  Future<void> _toggleLecture(Lecture lecture) async {
    try {
      if (_current?.id == lecture.id && _isPlaying) {
        await _player.pause();
        return;
      }
      if (_current?.id == lecture.id && !_isPlaying) {
        await _player.resume();
        return;
      }
      setState(() {
        _current = lecture;
        _loading = true;
        _position = Duration.zero;
        _duration = Duration.zero;
      });
      await _player.stop();
      await _player.play(AssetSource(lecture.mediaUrl));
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
    final bg = isDark ? const Color(0xFF0B1623) : const Color(0xFFF5F6F8);
    final appBar = isDark ? const Color(0xFF1E3A5F) : const Color(0xFF1565A8);
    const gold = Color(0xFFB8922A);
    final categories = ['الكل', ...LectureData.getCategories()];
    final lectures = LectureData.getLecturesByCategory(_selectedCategory);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const ResponsiveAppBarTitle(
          icon: Icons.school_rounded,
          iconColor: Color(0xFFD4AC4E),
          title: 'المحاضرات والدروس',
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
                    const Icon(Icons.offline_pin_rounded,
                        color: gold, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'دروس وتلاوات محفوظة داخل التطبيق — تعمل بالكامل بدون إنترنت',
                        style: GoogleFonts.amiri(
                            fontSize: 13,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF333333)),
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
                            style: GoogleFonts.amiri(fontSize: 13)),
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
                constraints: const BoxConstraints(maxWidth: 1000),
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(Responsive.pagePadding(context),
                      6, Responsive.pagePadding(context), 16),
                  itemCount: lectures.length,
                  itemBuilder: (context, index) {
                    final lecture = lectures[index];
                    final isCurrent = _current?.id == lecture.id;
                    final playing = isCurrent && _isPlaying;
                    final surface =
                        isDark ? const Color(0xFF132033) : Colors.white;
                    final text =
                        isDark ? Colors.white : const Color(0xFF1A1A1A);
                    final muted =
                        isDark ? Colors.white70 : const Color(0xFF555555);
                    final compact = Responsive.width(context) < 360;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.all(compact ? 10 : 12),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCurrent
                              ? gold
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : const Color(0xFFE1E7EF)),
                          width: isCurrent ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: compact ? 44 : 52,
                            height: compact ? 44 : 52,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isDark
                                    ? const [
                                        Color(0xFF1B4B70),
                                        Color(0xFF0E2A3F)
                                      ]
                                    : const [
                                        Color(0xFFDFF0FE),
                                        Color(0xFFF4F9FF)
                                      ],
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Image.asset(
                              'assets/icons/lectures.png',
                              width: compact ? 30 : 36,
                              height: compact ? 30 : 36,
                              errorBuilder: (_, __, ___) => Icon(
                                  Icons.school_rounded,
                                  color: gold,
                                  size: compact ? 24 : 28),
                            ),
                          ),
                          SizedBox(width: compact ? 8 : 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lecture.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.amiri(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.bold,
                                      color: text),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${lecture.speaker} · ${lecture.duration}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.amiri(
                                      fontSize: 11.5, color: muted),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'محفوظ أوفلاين',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.amiri(
                                      fontSize: 10.5,
                                      color: gold,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            constraints: const BoxConstraints(
                                minWidth: 40, minHeight: 40),
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _toggleLecture(lecture),
                            icon: Icon(
                              playing
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: const Color(0xFF1565A8),
                              size: compact ? 32 : 36,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          if (_current != null)
            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF132033) : Colors.white,
                  border: Border(
                      top: BorderSide(color: gold.withValues(alpha: 0.35))),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.graphic_eq_rounded,
                                color: gold, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _current!.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.amiri(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_fmt(_position)} / ${_duration.inMilliseconds > 0 ? _fmt(_duration) : _current!.duration}',
                              style: GoogleFonts.amiri(
                                fontSize: 11.5,
                                color: isDark
                                    ? Colors.white70
                                    : const Color(0xFF555555),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _duration.inMilliseconds > 0
                                ? (_position.inMilliseconds /
                                        _duration.inMilliseconds)
                                    .clamp(0.0, 1.0)
                                : 0.0,
                            minHeight: 4,
                            backgroundColor: gold.withValues(alpha: 0.15),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(gold),
                          ),
                        ),
                        if (_loading) const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
