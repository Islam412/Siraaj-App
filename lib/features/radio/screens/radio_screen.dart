import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../data/radio_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class RadioScreen extends ConsumerStatefulWidget {
  const RadioScreen({super.key});

  @override
  ConsumerState<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends ConsumerState<RadioScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  RadioStation? _currentStation;
  bool _isPlaying = false;
  bool _isLoading = false;
  String _selectedCountry = 'أوفلاين';
  Map<String, bool> _stationAvailability = {};

  @override
  void initState() {
    super.initState();
    _setupAudioPlayer();
  }

  void _setupAudioPlayer() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.playing) {
        setState(() {
          _isPlaying = true;
          _isLoading = false;
          if (_currentStation != null) {
            _stationAvailability[_currentStation!.id] = true;
          }
        });
      } else if (state == PlayerState.paused || state == PlayerState.stopped) {
        setState(() {
          _isPlaying = false;
          _isLoading = false;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      setState(() {
        _isPlaying = false;
        _isLoading = false;
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playStation(RadioStation station) async {
    try {
      if (_currentStation?.id == station.id && _isPlaying) {
        await _audioPlayer.pause();
        setState(() {
          _isPlaying = false;
        });
      } else {
        setState(() {
          _currentStation = station;
          _isLoading = true;
          _isPlaying = false;
        });

        await _audioPlayer.stop();
        final asset = (station.assetPath ?? '').trim();
        final alternative = (station.alternativeUrl ?? '').trim();
        if (asset.isNotEmpty) {
          await _audioPlayer.play(AssetSource(asset));
        } else {
          if (station.streamUrl.trim().isEmpty) {
            throw Exception('missing stream url');
          }
          if (station.streamUrl.startsWith('http')) {
            await _audioPlayer.play(UrlSource(station.streamUrl));
          } else {
            await _audioPlayer.play(AssetSource(station.streamUrl));
          }

          // محاولة تشغيل الرابط البديل إذا فشل الأول
          if (alternative.isNotEmpty && !_isPlaying) {
            await Future.delayed(const Duration(seconds: 5));
            if (!_isPlaying) {
              await _audioPlayer.play(
                alternative.startsWith('http')
                    ? UrlSource(alternative)
                    : AssetSource(alternative),
              );
            }
          }
        }
      }
    } catch (e) {
      setState(() {
        _isPlaying = false;
        _isLoading = false;
        if (_currentStation != null) {
          _stationAvailability[_currentStation!.id] = false;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            station.assetPath != null
                ? 'تعذر تشغيل التلاوة المحفوظة'
                : 'هذه المحطة بث مباشر وتحتاج اتصال إنترنت (المحطات الأوفلاين متاحة دائماً)',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  List<RadioStation> _getFilteredStations(List<RadioStation> all) {
    if (_selectedCountry == 'أوفلاين') {
      return all
          .where((s) =>
              s.country == 'أوفلاين' || (s.assetPath ?? '').trim().isNotEmpty)
          .toList();
    }
    if (_selectedCountry == 'الكل') return all;
    return all.where((s) => s.country == _selectedCountry).toList();
  }

  Color _getStatusColor(String stationId) {
    final status = _stationAvailability[stationId];
    if (status == true) return Colors.green;
    if (status == false) return Colors.red;
    return Colors.orange;
  }

  String _getStatusText(String stationId) {
    final status = _stationAvailability[stationId];
    if (status == true) return 'متاح';
    if (status == false) return 'غير متاح';
    return 'غير معروف';
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final allStations = content.radio.map(RadioStation.fromMap).toList();
    final countries = <String>[
      'أوفلاين',
      'الكل',
      ...allStations
          .where((s) =>
              s.country != 'أوفلاين' && (s.assetPath ?? '').trim().isEmpty)
          .map((s) => s.country)
          .toSet(),
    ];
    final filteredStations = _getFilteredStations(allStations);

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.radio,
          iconColor: AppColors.accent,
          title: 'إذاعة القرآن الكريم',
          fontSize: 22,
          iconSize: 23,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث الحالة',
            onPressed: () {
              setState(() {
                _stationAvailability.clear();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // فلتر الدول
          Container(
            width: double.infinity,
            color: AppColors.surface,
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Responsive.wideContentWidth),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Row(
                    children: countries.map((country) {
                      final isSelected = country == _selectedCountry;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          label: Text(
                            country,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.amiri(
                              fontSize: 14,
                              color: isSelected
                                  ? AppColors.accent
                                  : AppColors.text,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCountry = country;
                            });
                          },
                          backgroundColor: AppColors.surfaceAlt,
                          selectedColor:
                              AppColors.accent.withOpacity(0.22),
                          checkmarkColor: AppColors.accent,
                          side: BorderSide(color: AppColors.border),
                          labelStyle: AppText.amiri(
                            color: isSelected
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

          // مؤشر الحالة
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppColors.surface,
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  _buildLegendDot(Colors.green, 'متاح'),
                  _buildLegendDot(Colors.red, 'غير متاح'),
                  _buildLegendDot(Colors.orange, 'غير معروف'),
                ],
              ),
            ),
          ),

          // قائمة المحطات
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
                        16,
                        Responsive.pagePadding(context),
                        20,
                      ),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 280,
                        mainAxisExtent: narrow ? 286 : 300,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                      ),
                      itemCount: filteredStations.length,
                      itemBuilder: (context, index) {
                        final station = filteredStations[index];
                        final isCurrentStation =
                            _currentStation?.id == station.id;
                        return _buildStationCard(station, isCurrentStation);
                      },
                    );
                  },
                ),
              ),
            ),
          ),

          // مشغل الصوت السفلي
          if (_currentStation != null) _buildPlayerBar(),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: AppText.amiri(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }

  Widget _buildStationCard(RadioStation station, bool isCurrentStation) {
    final isPlaying = isCurrentStation && _isPlaying;
    final isLoading = isCurrentStation && _isLoading;
    final statusColor = _getStatusColor(station.id);
    final statusText = _getStatusText(station.id);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isCurrentStation
              ? AppColors.accent
              : AppColors.border,
          width: isCurrentStation ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isCurrentStation
                ? AppColors.accent.withOpacity(0.3)
                : Colors.black.withOpacity(0.2),
            blurRadius: isCurrentStation ? 15 : 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // الصورة
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(15)),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.primary, AppColors.primaryDark],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.radio,
                          size: 60,
                          color: isCurrentStation
                              ? AppColors.accent
                              : Colors.white70,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          station.flagEmoji,
                          style: const TextStyle(fontSize: 30),
                        ),
                      ],
                    ),
                  ),
                ),
                // LIVE indicator
                if (station.isLive)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Playing/Loading indicator
                if (isPlaying || isLoading)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.volume_up,
                              color: Colors.white,
                              size: 20,
                            ),
                    ),
                  ),
                // Status indicator
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // المعلومات
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  station.name,
                  style: AppText.amiri(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isCurrentStation
                        ? AppColors.accent
                        : AppColors.text,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  station.mosque,
                  style: AppText.amiri(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => _playStation(station),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPlaying
                          ? Colors.green
                          : (statusColor == Colors.red
                              ? Colors.grey
                              : AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        else
                          Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 20,
                            color: Colors.white,
                          ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            isLoading
                                ? 'جاري...'
                                : (isPlaying ? 'إيقاف' : 'استمع'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.amiri(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildPlayerBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.appBar,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Responsive.wideContentWidth),
          child: Row(
            children: [
              Icon(
                Icons.radio,
                color: AppColors.accent,
                size: Responsive.width(context) < 360 ? 30 : 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _currentStation!.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      _currentStation!.mosque,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 3,
                  ),
                )
              else
                IconButton(
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle : Icons.play_circle,
                    size: Responsive.width(context) < 360 ? 40 : 48,
                    color: _isPlaying ? Colors.green : AppColors.accent,
                  ),
                  onPressed: () => _playStation(_currentStation!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
