import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/offline/offline_quran_service.dart';
import '../../../core/responsive/responsive.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../core/content/content_providers.dart';
import '../../quran/data/reciter_audio.dart';
import '../../quran/data/reciters_data.dart';

class RecitationScreen extends ConsumerStatefulWidget {
  const RecitationScreen({super.key});

  @override
  ConsumerState<RecitationScreen> createState() => _RecitationScreenState();
}

class _AudioTrack {
  final String source;
  final bool isUrl;
  final int ayah;

  const _AudioTrack({
    required this.source,
    required this.isUrl,
    required this.ayah,
  });
}

class _RecitationScreenState extends ConsumerState<RecitationScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentSurah = 1;
  int _currentAyah = 1;
  String _currentSurahName = 'الفاتحة';
  int _ayahCount = 7;
  bool _isPlaying = false;
  bool _repeat = false;
  bool _loadingSurahs = true;
  List<Map<String, dynamic>> _surahs = [];
  String _selectedReciterId = 'ar.alafasy';

  List<_AudioTrack> _queue = [];
  int _queueIndex = 0;

  @override
  void initState() {
    super.initState();
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    _audioPlayer.onPlayerComplete.listen((_) => _handleTrackComplete());
    _loadSurahs();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadSurahs() async {
    try {
      final list = await OfflineQuranService.surahList();
      if (!mounted) return;
      setState(() {
        _surahs = list;
        _loadingSurahs = false;
        _syncSurahMeta();
      });
    } catch (_) {
      if (mounted) setState(() => _loadingSurahs = false);
    }
  }

  void _syncSurahMeta() {
    for (final s in _surahs) {
      if ((s['number'] as int?) == _currentSurah) {
        _currentSurahName = '${s['name'] ?? ''}';
        _ayahCount = (s['numberOfAyahs'] as int?) ?? 7;
        return;
      }
    }
  }

  List<Map<String, String>> _recitersFrom(ContentState content) {
    final list = <Map<String, String>>[];
    final seen = <String>{};
    for (final r in content.reciters) {
      final name = (r['name'] ?? '').trim();
      final id = (r['id'] ?? '').trim();
      if (name.isEmpty) continue;
      final safeId = id.isEmpty ? 'reciter_${list.length}' : id;
      if (!seen.add(safeId)) continue;
      list.add({
        'id': safeId,
        'name': name,
        'audioUrl': (r['audioUrl'] ?? '').trim(),
      });
    }
    if (list.isNotEmpty) return list;
    return RecitersData.reciters
        .map((r) => {
              'id': r.id,
              'name': r.name,
              'audioUrl': (r.audioUrl ?? '').trim(),
            })
        .toList();
  }

  Map<String, String> _selectedReciter(List<Map<String, String>> reciters) {
    for (final r in reciters) {
      if (r['id'] == _selectedReciterId) return r;
    }
    _selectedReciterId = reciters.first['id']!;
    return reciters.first;
  }

  Future<void> _togglePlayback() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    if (_queue.isNotEmpty &&
        _queueIndex >= 0 &&
        _queueIndex < _queue.length) {
      try {
        await _audioPlayer.resume();
        if (mounted) setState(() => _isPlaying = true);
        return;
      } catch (_) {
        // Fall through and restart from the current ayah.
      }
    }
    await _startPlaybackFromCurrentAyah();
  }

  Future<void> _startPlaybackFromCurrentAyah() async {
    final reciters = _recitersFrom(ref.read(contentProvider));
    final reciter = _selectedReciter(reciters);
    final rid = reciter['id']!;
    final urlTemplate = reciter['audioUrl'] ?? '';
    final start = _currentAyah.clamp(1, _ayahCount);
    final tracks = <_AudioTrack>[];

    if (ReciterAudio.hasOfflineSurah(rid, _currentSurah)) {
      final paths = ReciterAudio.ayahAssetPaths(
        rid,
        _currentSurah,
        _ayahCount,
        fromAyah: start,
      );
      for (var i = 0; i < paths.length; i++) {
        tracks.add(_AudioTrack(
          source: paths[i],
          isUrl: false,
          ayah: start + i,
        ));
      }
    } else if (urlTemplate.isNotEmpty) {
      final hasAyahTemplate = urlTemplate.contains('{ayah') ||
          urlTemplate.trim().endsWith('/');
      if (hasAyahTemplate) {
        for (var ayah = start; ayah <= _ayahCount; ayah++) {
          final url = ReciterAudio.resolveAudioUrl(
            urlTemplate,
            surahNumber: _currentSurah,
            ayahNumber: ayah,
          );
          if (url != null && url.isNotEmpty) {
            tracks.add(_AudioTrack(
              source: url,
              isUrl: url.startsWith('http'),
              ayah: ayah,
            ));
          }
        }
      } else {
        final url = ReciterAudio.resolveAudioUrl(
          urlTemplate,
          surahNumber: _currentSurah,
          ayahNumber: start,
        );
        if (url != null && url.isNotEmpty) {
          tracks.add(_AudioTrack(
            source: url,
            isUrl: url.startsWith('http'),
            ayah: start,
          ));
        }
      }
    }

    if (tracks.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'التلاوة الصوتية المحفوظة أوفلاين متاحة لسور مختارة (الفاتحة وقصار السور). النص متاح لكل القرآن بدون إنترنت.',
            style: AppText.amiri(),
          ),
          backgroundColor: AppColors.accent,
        ),
      );
      return;
    }

    setState(() {
      _queue = tracks;
      _queueIndex = 0;
      _currentAyah = tracks.first.ayah;
      _isPlaying = true;
    });
    await _playCurrentTrack();
  }

  Future<void> _playCurrentTrack() async {
    if (_queueIndex < 0 || _queueIndex >= _queue.length) {
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    final track = _queue[_queueIndex];
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(
        track.isUrl ? UrlSource(track.source) : AssetSource(track.source),
      );
      if (mounted) {
        setState(() {
          _currentAyah = track.ayah;
          _isPlaying = true;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isPlaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            track.isUrl
                ? 'تعذر تشغيل التلاوة عبر الإنترنت'
                : 'تعذر تشغيل التلاوة المحفوظة',
            style: AppText.amiri(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleTrackComplete() async {
    if (!mounted || !_isPlaying) return;
    if (_queueIndex + 1 < _queue.length) {
      _queueIndex++;
      await _playCurrentTrack();
    } else if (_repeat) {
      _queueIndex = 0;
      await _playCurrentTrack();
    } else {
      setState(() => _isPlaying = false);
    }
  }

  Future<void> _stopPlayback() async {
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _queue = [];
        _queueIndex = 0;
      });
    }
    try {
      await _audioPlayer.stop();
    } catch (_) {
      // Ignore stop failures on unsupported platforms.
    }
  }

  Future<void> _selectSurah(int number) async {
    if (number == _currentSurah) return;
    await _stopPlayback();
    if (!mounted) return;
    setState(() {
      _currentSurah = number;
      _currentAyah = 1;
      _syncSurahMeta();
    });
  }

  Future<void> _stepAyah(int delta) async {
    final next = (_currentAyah + delta).clamp(1, _ayahCount);
    if (next == _currentAyah) return;
    await _stopPlayback();
    if (!mounted) return;
    setState(() => _currentAyah = next);
  }

  Future<void> _restart() async {
    await _stopPlayback();
    if (!mounted) return;
    setState(() => _currentAyah = 1);
    await _startPlaybackFromCurrentAyah();
  }

  @override
  Widget build(BuildContext context) {
    final reciters = _recitersFrom(ref.watch(contentProvider));
    final reciter = _selectedReciter(reciters);

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.record_voice_over,
          iconColor: AppColors.accent,
          title: 'استماع وتسميع القرآن',
          fontSize: 21,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildReciterSelector(reciters, reciter),
          _buildSurahAyahDisplay(),
          _buildControlButtons(reciter),
          Expanded(child: _buildSurahList(reciter)),
        ],
      ),
    );
  }

  Widget _buildReciterSelector(
    List<Map<String, String>> reciters,
    Map<String, String> reciter,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.pagePadding(context), vertical: 12),
      color: AppColors.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'اختر القارئ:',
                style: AppText.amiri(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButton<String>(
                value: reciter['id'],
                isExpanded: true,
                dropdownColor: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                style: AppText.amiri(
                  fontSize: 16,
                  color: AppColors.text,
                ),
                icon: Icon(Icons.arrow_drop_down_rounded,
                    color: AppColors.accent),
                underline: Container(
                  height: 2,
                  color: AppColors.accent,
                ),
                items: reciters.map((item) {
                  return DropdownMenuItem<String>(
                    value: item['id'],
                    child: Text(
                      item['name'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                        fontSize: 16,
                        color: AppColors.text,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) async {
                  if (newValue == null || newValue == _selectedReciterId) return;
                  await _stopPlayback();
                  if (!mounted) return;
                  setState(() {
                    _selectedReciterId = newValue;
                    _currentAyah = 1;
                  });
                },
              ),
              const SizedBox(height: 4),
              Text(
                'لكل قارئ تسجيلاته الخاصة المحفوظة أوفلاين (الفاتحة وقصار السور)، ويمكن ربط رابط صوت لكل قارئ من لوحة التحكم.',
                style: AppText.amiri(
                  fontSize: 11.5,
                  color: AppColors.muted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahAyahDisplay() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
          horizontal: Responsive.pagePadding(context), vertical: 12),
      padding: EdgeInsets.all(Responsive.width(context) < 360 ? 16 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            _currentSurahName,
            textAlign: TextAlign.center,
            style: AppText.amiri(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildNavButton(
                'الآية السابقة',
                Icons.skip_previous,
                () => _stepAyah(-1),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'الآية $_currentAyah من $_ayahCount',
                  style: AppText.amiri(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildNavButton(
                'الآية التالية',
                Icons.skip_next,
                () => _stepAyah(1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton(String text, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text(
              text,
              style: AppText.amiri(
                fontSize: 12,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButtons(Map<String, String> reciter) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.pagePadding(context), vertical: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          _buildControlButton(
            'إعادة',
            Icons.replay,
            _restart,
          ),
          ElevatedButton.icon(
            onPressed: _togglePlayback,
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 32),
            label: Text(
              _isPlaying ? 'إيقاف' : 'تشغيل',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.amiri(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          _buildControlButton(
            'تكرار',
            Icons.repeat,
            () {
              setState(() => _repeat = !_repeat);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _repeat ? 'تم تشغيل تكرار السورة' : 'تم إيقاف تكرار السورة',
                    style: AppText.amiri(),
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            active: _repeat,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(
    String text,
    IconData icon,
    VoidCallback onTap, {
    bool active = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: active ? Colors.white : AppColors.accent, size: 24),
            const SizedBox(height: 4),
            Text(
              text,
              style: AppText.amiri(
                fontSize: 12,
                color: active ? Colors.white : AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahList(Map<String, String> reciter) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(Responsive.pagePadding(context), 16,
          Responsive.pagePadding(context), 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'سور القرآن:',
                style: AppText.amiri(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _loadingSurahs
                    ? Center(
                        child: CircularProgressIndicator(
                            color: AppColors.accent),
                      )
                    : ListView.builder(
                        itemCount: _surahs.length,
                        itemBuilder: (context, index) {
                          final surah = _surahs[index];
                          final number = (surah['number'] as int?) ?? index + 1;
                          final name = '${surah['name'] ?? ''}';
                          final count = (surah['numberOfAyahs'] as int?) ?? 0;
                          final selected = number == _currentSurah;
                          final downloadable = ReciterAudio.hasOfflineSurah(
                              reciter['id']!, number);
                          final hasRemote = (reciter['audioUrl'] ?? '').isNotEmpty;
                          final playable = downloadable || hasRemote;
                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '$number',
                                  style: AppText.amiri(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.accent,
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.amiri(
                                fontSize: 16,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.text,
                              ),
                            ),
                            subtitle: Text(
                              playable
                                  ? '$count آية · متاحة صوتياً'
                                  : '$count آية · النص متاح بدون صوت',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.amiri(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(
                                selected && _isPlaying
                                    ? Icons.pause_circle
                                    : Icons.play_circle,
                                color: playable
                                    ? AppColors.accent
                                    : AppColors.muted,
                              ),
                              tooltip: 'تشغيل السورة',
                              onPressed: () async {
                                if (number != _currentSurah) {
                                  await _selectSurah(number);
                                  if (!mounted) return;
                                  await _startPlaybackFromCurrentAyah();
                                } else if (_isPlaying) {
                                  await _togglePlayback();
                                } else {
                                  await _startPlaybackFromCurrentAyah();
                                }
                              },
                            ),
                            onTap: () => _selectSurah(number),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
