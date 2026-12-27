import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/prayer_providers.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/responsive/responsive.dart';
import '../data/cities_data.dart';
import '../services/prayer_time_service.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class PrayerScreen extends ConsumerStatefulWidget {
  const PrayerScreen({super.key});

  @override
  ConsumerState<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends ConsumerState<PrayerScreen> {
  bool _is24HourFormat = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _is24HourFormat = prefs.getBool('is24HourFormat') ?? true;
    });
  }

  Future<void> _toggleTimeFormat() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _is24HourFormat = !_is24HourFormat;
    });
    await prefs.setBool('is24HourFormat', _is24HourFormat);
  }

  String _formatDuration(Duration duration) {
    final d = duration.isNegative ? Duration.zero : duration;
    return '${d.inHours.toString().padLeft(2, '0')}:${(d.inMinutes % 60).toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _selectManualCity() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => const CitySelectionDialog(),
    );
    if (result == null) return;
    final lat = double.tryParse(result['latitude'] ?? '');
    final lng = double.tryParse(result['longitude'] ?? '');
    final fallback =
        CitiesData.getCityByName(result['name'] ?? '', result['country'] ?? '');
    if (lat == null || lng == null) {
      if (fallback == null) return;
    }
    await ref.read(prayerProvider.notifier).setManualLocation(
          latitude: lat ?? fallback!.latitude,
          longitude: lng ?? fallback!.longitude,
          city: result['name'] ?? fallback?.name ?? '',
          country: result['country'] ?? fallback?.country ?? '',
        );
  }

  @override
  Widget build(BuildContext context) {
    final prayer = ref.watch(prayerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.background;
    final appBar = isDark ? AppColors.appBar : AppColors.primary;
    final gold = AppColors.accent;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const ResponsiveAppBarTitle(
          title: 'أوقات الصلاة',
          fontSize: 20,
        ),
        actions: [
          IconButton(
            tooltip: 'الأذان والتذكيرات',
            icon: Icon(Icons.notifications_active_rounded,
                color: AppColors.accentLight),
            onPressed: () => context.push('/reminders'),
          ),
          IconButton(
            tooltip: _is24HourFormat ? 'نظام 12 ساعة' : 'نظام 24 ساعة',
            icon: Icon(
              _is24HourFormat
                  ? Icons.access_time_filled_rounded
                  : Icons.access_time_rounded,
              color: AppColors.accentLight,
            ),
            onPressed: _toggleTimeFormat,
          ),
          IconButton(
            tooltip: 'تحديث الموقع الحالي',
            icon: const Icon(Icons.my_location_rounded),
            onPressed: prayer.loading
                ? null
                : () => ref.read(prayerProvider.notifier).refreshLocation(),
          ),
          IconButton(
            tooltip: 'اختيار مدينة',
            icon: const Icon(Icons.location_city_rounded),
            onPressed: _selectManualCity,
          ),
        ],
      ),
      body: !prayer.initialized || (prayer.loading && prayer.times.isEmpty)
          ? Center(child: CircularProgressIndicator(color: gold))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: SingleChildScrollView(
                  padding: Responsive.pageInsets(context, top: 14, bottom: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildLocationCard(prayer, isDark),
                      if (prayer.error != null) ...[
                        const SizedBox(height: 10),
                        _buildErrorCard(prayer.error!, isDark),
                      ],
                      const SizedBox(height: 14),
                      _buildNextPrayerCard(prayer, isDark),
                      const SizedBox(height: 16),
                      _buildPrayerTimesList(prayer, isDark),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 15, color: gold),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'طريقة الحساب: أم القرى · المواقيت مشتركة بين الرئيسية والقبلة',
                              textAlign: TextAlign.center,
                              style: AppText.amiri(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.white70
                                    : AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLocationCard(PrayerState prayer, bool isDark) {
    final gold = AppColors.accent;
    final surface = isDark ? AppColors.surface : Colors.white;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final hasCity = prayer.isManualLocation && prayer.city.isNotEmpty;
    final label = hasCity
        ? '${prayer.city}، ${prayer.country}'
        : prayer.hasLocation
            ? 'الموقع الحالي (${prayer.latitude!.toStringAsFixed(2)}، ${prayer.longitude!.toStringAsFixed(2)})'
            : 'لم يتم تحديد الموقع بعد';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              hasCity ? Icons.location_city_rounded : Icons.my_location_rounded,
              color: gold,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.amiri(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: text,
                  ),
                ),
                Text(
                  hasCity
                      ? 'موقع مختار يدوياً'
                      : 'يُستخدم نفس الموقع في الرئيسية والقبلة',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.amiri(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
          if (prayer.loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: gold),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String message, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Colors.orange, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppText.amiri(
                fontSize: 12.5,
                color: isDark ? Colors.white70 : AppColors.muted,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextPrayerCard(PrayerState prayer, bool isDark) {
    final time = prayer.nextPrayerTime;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [AppColors.appBar, AppColors.primaryDark]
              : [AppColors.primary, AppColors.primaryLight],
        ),
      ),
      child: Column(
        children: [
          const Icon(Icons.access_time_filled_rounded,
              color: Colors.white70, size: 30),
          const SizedBox(height: 6),
          Text(
            'الصلاة التالية',
            style: AppText.amiri(fontSize: 15, color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            prayer.nextPrayerNameAr,
            style: AppText.amiri(
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Text(
              _formatDuration(prayer.timeRemaining),
              style: AppText.amiri(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            time != null
                ? 'الساعة ${PrayerTimeService.formatTime(time, _is24HourFormat)}'
                : '--:--',
            style: AppText.amiri(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.accentSoft,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesList(PrayerState prayer, bool isDark) {
    final surface = isDark ? AppColors.surface : Colors.white;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final gold = AppColors.accent;

    final prayers = [
      {'name': 'الفجر', 'key': 'Fajr', 'icon': Icons.nightlight_round},
      {'name': 'الشروق', 'key': 'Sunrise', 'icon': Icons.wb_twilight_rounded},
      {'name': 'الظهر', 'key': 'Dhuhr', 'icon': Icons.wb_sunny_rounded},
      {'name': 'العصر', 'key': 'Asr', 'icon': Icons.wb_cloudy_rounded},
      {'name': 'المغرب', 'key': 'Maghrib', 'icon': Icons.nights_stay_rounded},
      {'name': 'العشاء', 'key': 'Isha', 'icon': Icons.dark_mode_rounded},
    ];

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.border,
        ),
      ),
      child: Column(
        children: prayers.map((p) {
          final key = p['key'] as String;
          final time = prayer.times[key];
          final isNext = key == prayer.nextPrayerKey;
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: isNext
                  ? AppColors.primary
                      .withValues(alpha: isDark ? 0.35 : 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isNext
                    ? AppColors.primary
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : AppColors.surfaceAlt),
                width: isNext ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  p['icon'] as IconData,
                  color: isNext ? gold : muted,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    p['name'] as String,
                    style: AppText.amiri(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: text,
                    ),
                  ),
                ),
                if (isNext)
                  Container(
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'التالية',
                      style: AppText.amiri(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Text(
                  time != null
                      ? PrayerTimeService.formatTime(time, _is24HourFormat)
                      : '--:--',
                  maxLines: 1,
                  style: AppText.amiri(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: isNext ? gold : text,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CitySelectionDialog extends ConsumerStatefulWidget {
  const CitySelectionDialog({super.key});

  @override
  ConsumerState<CitySelectionDialog> createState() => _CitySelectionDialogState();
}

class _CitySelectionDialogState extends ConsumerState<CitySelectionDialog> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final allCities = content.loaded && content.cities.isNotEmpty
        ? citiesFromMaps(content.cities)
        : CitiesData.cities;
    final filteredCities =
        searchCityList(allCities, _searchController.text.trim());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.surface : Colors.white;
    final text = isDark ? Colors.white : AppColors.text;
    final muted = isDark ? Colors.white70 : AppColors.muted;
    final gold = AppColors.accent;

    return Dialog(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: Responsive.dialogWidth(context, 520),
        height: Responsive.sheetHeight(context, fraction: 0.7, max: 620),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_city_rounded, color: gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'اختر المدينة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: text,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: muted),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                style: AppText.amiri(color: text),
                decoration: InputDecoration(
                  hintText: 'ابحث عن مدينة...',
                  hintStyle: AppText.amiri(color: muted),
                  prefixIcon: Icon(Icons.search_rounded, color: gold),
                  filled: true,
                  fillColor: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : AppColors.surfaceAlt,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() {});
                },
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filteredCities.isEmpty
                    ? Center(
                        child: Text(
                          'لا توجد نتائج',
                          style: AppText.amiri(color: muted),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredCities.length,
                        itemBuilder: (context, index) {
                          final city = filteredCities[index];
                          return ListTile(
                            leading: Icon(Icons.location_on_rounded, color: gold),
                            title: Text(
                              city.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  AppText.amiri(fontSize: 16, color: text),
                            ),
                            subtitle: Text(
                              city.country,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.amiri(
                                  fontSize: 12.5, color: muted),
                            ),
                            onTap: () => Navigator.pop(context, {
                              'name': city.name,
                              'country': city.country,
                              'latitude': '${city.latitude}',
                              'longitude': '${city.longitude}',
                            }),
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
