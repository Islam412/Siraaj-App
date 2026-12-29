import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/offline/offline_quran_service.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../../quran/data/reciter_audio.dart';
import '../../quran/data/reciters_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({super.key});

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentSurah = 1;
  bool _isPlaying = false;
  String _selectedReciterId = 'ar.alafasy';
  List<dynamic> _surahs = [];
  List<dynamic> _ayahs = [];
  List<dynamic> _tafsirs = [];
  bool _isLoading = true;
  String _selectedTafsir = 'ar.muyassar';
  int _currentPlayingAyah = -1;
  double _fontSize = 36.0; // حجم الخط الافتراضي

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

  final List<Map<String, String>> _availableTafsirs = [
    {'name': 'التفسير الميسر (أوفلاين)', 'id': 'ar.muyassar'},
  ];

  @override
  void initState() {
    super.initState();
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentPlayingAyah = -1;
        });
      }
    });
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final surahs = await OfflineQuranService.surahList();
      if (!mounted) return;
      setState(() {
        _surahs = surahs;
        _isLoading = false;
      });
      await _loadAyahsAndTafsir(1);
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadAyahsAndTafsir(int surahNumber) async {
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    setState(() {
      _currentSurah = surahNumber;
      _isLoading = true;
      _isPlaying = false;
      _currentPlayingAyah = -1;
    });

    try {
      final localAyahs = await OfflineQuranService.ayahs(surahNumber);
      final localTafsirs = await OfflineQuranService.tafsirAyahs(surahNumber);
      if (!mounted) return;
      setState(() {
        _ayahs = localAyahs;
        _tafsirs = localTafsirs;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('تعذر تحميل السورة من الملفات المحلية',
                  style: AppText.amiri())),
        );
      }
    }
  }

  Future<void> _playAyah(int ayahIndex) async {
    try {
      final ayahNo =
          (_ayahs[ayahIndex]['numberInSurah'] as int?) ?? (ayahIndex + 1);
      final reciters = _recitersFrom(ref.read(contentProvider));
      final reciter = _selectedReciter(reciters);
      final rid = reciter['id']!;
      final assetPath = ReciterAudio.assetPath(rid, _currentSurah, ayahNo);
      final audioUrl = ReciterAudio.resolveAudioUrl(
        reciter['audioUrl'],
        surahNumber: _currentSurah,
        ayahNumber: ayahNo,
      );
      final hasRemote = audioUrl != null &&
          audioUrl.isNotEmpty &&
          (ReciterAudio.isRemoteTemplate(reciter['audioUrl']) ||
              audioUrl.startsWith('audio/'));
      if (assetPath == null && !hasRemote) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'تلاوة هذا القارئ المحفوظة أوفلاين متاحة لسور مختارة (الفاتحة وقصار السور). اختر سورة من هذه السور أو أضف رابط صوت للقارئ من لوحة التحكم.',
                style: AppText.amiri(),
              ),
              backgroundColor: AppColors.accent,
            ),
          );
        }
        return;
      }

      if (_isPlaying && _currentPlayingAyah == ayahIndex) {
        await _audioPlayer.pause();
        setState(() => _isPlaying = false);
      } else {
        await _audioPlayer.stop();
        if (assetPath != null) {
          await _audioPlayer.play(AssetSource(assetPath));
        } else if (audioUrl!.startsWith('http')) {
          await _audioPlayer.play(UrlSource(audioUrl));
        } else {
          await _audioPlayer.play(
            AssetSource(audioUrl.replaceFirst('assets/', '')),
          );
        }
        setState(() {
          _isPlaying = true;
          _currentPlayingAyah = ayahIndex;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('تعذر تشغيل التلاوة',
                  style: AppText.amiri()),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showTafsirDialog(int ayahIndex) {
    if (_tafsirs.isEmpty || ayahIndex >= _tafsirs.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('التفسير غير متوفر', style: AppText.amiri())),
      );
      return;
    }

    final tafsir = _tafsirs[ayahIndex]['text'];
    final ayahNumber = _ayahs[ayahIndex]['numberInSurah'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => ResponsiveSheetBody(
        padding: const EdgeInsets.all(24),
        maxWidth: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text('$ayahNumber',
                      style: AppText.amiri(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accent)),
                ),
                const Spacer(),
                Text('التفسير',
                    style: AppText.amiri(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accent)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: Text(
                tafsir,
                style: AppText.amiri(
                    fontSize: 16, color: AppColors.text, height: 2),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSurahSelector() {
    if (_surahs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('جاري تحميل السور...', style: AppText.amiri())),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.sheetWidth(sheetContext, max: 640),
            maxHeight:
                Responsive.sheetHeight(sheetContext, fraction: 0.78, max: 600),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('اختر السورة',
                    style: AppText.amiri(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accent)),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: _surahs.length,
                    itemBuilder: (context, index) {
                      final surah = _surahs[index];
                      final isSelected = surah['number'] == _currentSurah;
                      final ayahsCount =
                          surah['ayahs'] != null ? surah['ayahs'].length : 0;
                      final revelationType = surah['revelationType'] ?? '';

                      return ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.accent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${surah['number']}',
                              style: AppText.amiri(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          surah['name'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(
                              fontSize: 18,
                              color: AppColors.text,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal),
                        ),
                        subtitle: Text(
                          '$ayahsCount آية - ${revelationType == 'Meccan' ? 'مكية' : 'مدنية'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(
                              fontSize: 12, color: AppColors.muted),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check, color: AppColors.accent)
                            : null,
                        onTap: () {
                          _loadAyahsAndTafsir(surah['number']);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showReciterSelector() {
    final reciters = _recitersFrom(ref.read(contentProvider));
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.sheetWidth(sheetContext, max: 640),
            maxHeight:
                Responsive.sheetHeight(sheetContext, fraction: 0.7, max: 520),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('اختر القارئ',
                    style: AppText.amiri(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accent)),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: reciters.length,
                    itemBuilder: (context, index) {
                      final reciter = reciters[index];
                      final isSelected = reciter['id'] == _selectedReciterId;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? AppColors.accent
                              : AppColors.accent.withOpacity(0.2),
                          child: Icon(Icons.record_voice_over,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.accent),
                        ),
                        title: Text(
                          reciter['name']!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(
                              fontSize: 16,
                              color: AppColors.text,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check, color: AppColors.accent)
                            : null,
                        onTap: () {
                          setState(() {
                            _selectedReciterId = reciter['id']!;
                            _isPlaying = false;
                            _currentPlayingAyah = -1;
                          });
                          _audioPlayer.stop();
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.menu_book,
          iconColor: AppColors.accent,
          title: 'قراءة القرآن',
          fontSize: 21,
        ),
        actions: [
          IconButton(
            icon: Icon(_fontSize > 28 ? Icons.zoom_out : Icons.zoom_in,
                color: Colors.white),
            onPressed: () {
              setState(() {
                if (_fontSize > 20) {
                  _fontSize -= 4;
                } else {
                  _fontSize = 48;
                }
              });
            },
            tooltip: _fontSize > 28 ? 'تصغير الخط' : 'تكبير الخط',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.book, color: Colors.white),
            color: AppColors.surface,
            onSelected: (value) {
              setState(() => _selectedTafsir = value);
              _loadAyahsAndTafsir(_currentSurah);
            },
            itemBuilder: (context) => _availableTafsirs.map((tafsir) {
              return PopupMenuItem(
                value: tafsir['id'],
                child: Row(
                  children: [
                    if (_selectedTafsir == tafsir['id'])
                      Icon(Icons.check, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Text(tafsir['name']!,
                        style: AppText.amiri(color: AppColors.text)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(color: AppColors.accent))
          : Column(
              children: [
                _buildTopControls(),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: ListView.builder(
                        padding:
                            Responsive.pageInsets(context, top: 16, bottom: 24),
                        itemCount: _ayahs.length,
                        itemBuilder: (context, index) =>
                            _buildAyahCard(_ayahs[index], index),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildTopControls() {
    dynamic currentSurahData;
    if (_surahs.isNotEmpty) {
      currentSurahData = _surahs.firstWhere(
        (s) => s['number'] == _currentSurah,
        orElse: () => {'name': '', 'ayahs': []},
      );
    } else {
      currentSurahData = {'name': '', 'ayahs': []};
    }

    final ayahsCount = currentSurahData['ayahs'] != null
        ? currentSurahData['ayahs'].length
        : 0;
    final surahName = currentSurahData['name'] ?? '';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Responsive.isCompact(context) ? 14 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.appBar, AppColors.primary],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Text(
                'سورة $surahName',
                style: AppText.amiri(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              Text(
                '$ayahsCount آية',
                style: AppText.amiri(
                    fontSize: 14, color: Colors.white.withOpacity(0.8)),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showSurahSelector,
                      icon: const Icon(Icons.menu_book, size: 20),
                      label: Text('فهرس السور',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(
                              fontSize: 14, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showReciterSelector,
                      icon: const Icon(Icons.record_voice_over, size: 20),
                      label: Text('القراء',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.amiri(
                              fontSize: 14, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAyahCard(dynamic ayah, int index) {
    final isPlaying = _isPlaying && _currentPlayingAyah == index;
    final ayahText = ayah['text'] ?? '';

    return GestureDetector(
      onTap: () => _showTafsirDialog(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isPlaying
                  ? AppColors.accent
                  : AppColors.accent.withOpacity(0.3),
              width: isPlaying ? 2 : 1),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isPlaying
                        ? AppColors.accent
                        : AppColors.accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${ayah['numberInSurah']}',
                    style: AppText.amiri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isPlaying ? Colors.white : AppColors.accent,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    isPlaying ? Icons.pause_circle : Icons.play_circle,
                    color: isPlaying
                        ? AppColors.accent
                        : AppColors.accent,
                    size: 36,
                  ),
                  onPressed: () => _playAyah(index),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              ayahText,
              style: AppText.amiri(
                fontSize: _fontSize,
                height: 2.3,
                color: AppColors.text,
              ),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.auto_stories,
                    color: AppColors.accent.withOpacity(0.7), size: 16),
                const SizedBox(width: 6),
                Text(
                  'اضغط لعرض التفسير',
                  style: AppText.amiri(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
