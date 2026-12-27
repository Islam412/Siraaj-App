import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/responsive/responsive.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../core/content/content_providers.dart';

class RecitationScreen extends ConsumerStatefulWidget {
  const RecitationScreen({super.key});

  @override
  ConsumerState<RecitationScreen> createState() => _RecitationScreenState();
}

class _RecitationScreenState extends ConsumerState<RecitationScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentAyah = 1;
  bool _isPlaying = false;
  String _selectedReciter = 'مشاري العفاسي';

  final List<String> _defaultReciters = [
    'مشاري العفاسي',
    'عبد الرحمن السديس',
    'سعد الغامدي',
    'أحمد العجمي',
    'ماهر المعيقلي',
  ];

  List<String> _recitersFrom(ContentState content) {
    if (!content.loaded || content.reciters.isEmpty) return _defaultReciters;
    final names = <String>[];
    for (final r in content.reciters) {
      final name = (r['name'] ?? '').trim();
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    return names.isEmpty ? _defaultReciters : names;
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAyah() async {
    try {
      // تلاوة محفوظة داخل التطبيق (تعمل بدون إنترنت)
      const url = 'audio/surahs/1.mp3';

      if (_isPlaying) {
        await _audioPlayer.pause();
        setState(() => _isPlaying = false);
      } else {
        await _audioPlayer.play(AssetSource(url));
        setState(() => _isPlaying = true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ في التشغيل', style: AppText.amiri()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: Colors.white,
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
          // اختيار القارئ
          _buildReciterSelector(),

          // عرض السورة والآية
          _buildSurahAyahDisplay(),

          // أزرار التحكم
          _buildControlButtons(),

          // قائمة السور
          Expanded(child: _buildSurahList()),
        ],
      ),
    );
  }

  Widget _buildReciterSelector() {
    final reciters = _recitersFrom(ref.watch(contentProvider));
    if (!reciters.contains(_selectedReciter)) {
      _selectedReciter = reciters.first;
    }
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
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: _selectedReciter,
                isExpanded: true,
                dropdownColor: AppColors.appBar,
                style: AppText.amiri(
                  fontSize: 16,
                  color: Colors.white,
                ),
                underline: Container(
                  height: 2,
                  color: AppColors.accent,
                ),
                items: reciters.map((String reciter) {
                  return DropdownMenuItem<String>(
                    value: reciter,
                    child: Text(reciter),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedReciter = newValue!;
                  });
                },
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
            'سورة الفاتحة',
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
              _buildNavButton('السورة السابقة', Icons.skip_previous, () {}),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'الآية $_currentAyah',
                  style: AppText.amiri(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildNavButton('الآية التالية', Icons.skip_next, () {
                setState(() => _currentAyah++);
              }),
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
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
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

  Widget _buildControlButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.pagePadding(context), vertical: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          _buildControlButton(
            'إعادة',
            Icons.replay,
            () {
              _audioPlayer.seek(Duration.zero);
            },
          ),
          ElevatedButton.icon(
            onPressed: _playAyah,
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 32),
            label: Text(
              _isPlaying ? 'إيقاف' : 'تشغيل',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  AppText.amiri(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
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
              _audioPlayer.setReleaseMode(ReleaseMode.loop);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(String text, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accent),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.accent, size: 24),
            const SizedBox(height: 4),
            Text(
              text,
              style: AppText.amiri(
                fontSize: 12,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahList() {
    final surahs = [
      {'name': 'الفاتحة', 'ayahs': 7},
      {'name': 'البقرة', 'ayahs': 286},
      {'name': 'آل عمران', 'ayahs': 200},
      {'name': 'النساء', 'ayahs': 176},
      {'name': 'المائدة', 'ayahs': 120},
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(Responsive.pagePadding(context), 16,
          Responsive.pagePadding(context), 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                child: ListView.builder(
                  itemCount: surahs.length,
                  itemBuilder: (context, index) {
                    final surah = surahs[index];
                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: AppText.amiri(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        surah['name'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.amiri(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      subtitle: Text(
                        '${surah['ayahs']} آية',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.amiri(
                          fontSize: 12,
                          color: Colors.white54,
                        ),
                      ),
                      trailing: IconButton(
                        icon: Icon(Icons.play_circle,
                            color: AppColors.accent),
                        onPressed: () {
                          setState(() {
                            _currentAyah = 1;
                          });
                        },
                      ),
                      onTap: () {
                        setState(() {
                          _currentAyah = 1;
                        });
                      },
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
