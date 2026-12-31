import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/prayer/services/prayer_time_service.dart';
import '../../features/qibla/services/qibla_service.dart';

class PrayerState {
  final bool initialized;
  final bool loading;
  final bool isManualLocation;
  final double? latitude;
  final double? longitude;
  final String city;
  final String country;
  final String method;
  final Map<String, DateTime> times;
  final String nextPrayerKey;
  final DateTime? nextPrayerTime;
  final Duration timeRemaining;
  final String? error;
  final DateTime? now;

  const PrayerState({
    this.initialized = false,
    this.loading = false,
    this.isManualLocation = false,
    this.latitude,
    this.longitude,
    this.city = '',
    this.country = '',
    this.method = 'UmmAlQura',
    this.times = const {},
    this.nextPrayerKey = 'Fajr',
    this.nextPrayerTime,
    this.timeRemaining = Duration.zero,
    this.error,
    this.now,
  });

  bool get hasLocation => latitude != null && longitude != null;

  double? get qiblaDirection => hasLocation
      ? QiblaService.calculateQiblaDirection(latitude!, longitude!)
      : null;

  double? get distanceToKaaba => hasLocation
      ? QiblaService.calculateDistance(latitude!, longitude!)
      : null;

  String get nextPrayerNameAr =>
      PrayerTimeService.getArabicPrayerName(nextPrayerKey);

  String get nextPrayerNameEn {
    const names = {
      'Fajr': 'Fajr',
      'Sunrise': 'Sunrise',
      'Dhuhr': 'Dhuhr',
      'Asr': 'Asr',
      'Maghrib': 'Maghrib',
      'Isha': 'Isha',
    };
    return names[nextPrayerKey] ?? nextPrayerKey;
  }

  String nextPrayerNameFor(String languageCode) =>
      languageCode == 'en' ? nextPrayerNameEn : nextPrayerNameAr;

  String gregorianDateLabelFor(String languageCode) {
    final date = now ?? DateTime.now();
    final isEn = languageCode == 'en';
    try {
      return DateFormat(
        isEn ? 'EEEE, d MMMM yyyy' : 'EEEE، d MMMM yyyy',
        isEn ? 'en' : 'ar',
      ).format(date);
    } catch (_) {
      return DateFormat('EEEE, d MMMM yyyy').format(date);
    }
  }

  String get gregorianDateLabel => gregorianDateLabelFor('ar');

  String hijriDateLabelFor(String languageCode) {
    try {
      const monthsAr = [
        'محرم',
        'صفر',
        'ربيع الأول',
        'ربيع الآخر',
        'جمادى الأولى',
        'جمادى الآخرة',
        'رجب',
        'شعبان',
        'رمضان',
        'شوال',
        'ذو القعدة',
        'ذو الحجة',
      ];
      const monthsEn = [
        'Muharram',
        'Safar',
        'Rabi’ al-Awwal',
        'Rabi’ al-Thani',
        'Jumada al-Ula',
        'Jumada al-Akhirah',
        'Rajab',
        'Sha’ban',
        'Ramadan',
        'Shawwal',
        'Dhu al-Qi’dah',
        'Dhu al-Hijjah',
      ];
      final h = HijriCalendar.fromDate(now ?? DateTime.now());
      if (languageCode == 'en') {
        return '${h.hDay} ${monthsEn[h.hMonth - 1]} ${h.hYear} AH';
      }
      return '${h.hDay} ${monthsAr[h.hMonth - 1]} ${h.hYear}هـ';
    } catch (_) {
      return '';
    }
  }

  String get hijriDateLabel => hijriDateLabelFor('ar');

  PrayerState copyWith({
    bool? initialized,
    bool? loading,
    bool? isManualLocation,
    double? latitude,
    double? longitude,
    String? city,
    String? country,
    String? method,
    Map<String, DateTime>? times,
    String? nextPrayerKey,
    DateTime? nextPrayerTime,
    Duration? timeRemaining,
    String? error,
    bool clearError = false,
    DateTime? now,
  }) {
    return PrayerState(
      initialized: initialized ?? this.initialized,
      loading: loading ?? this.loading,
      isManualLocation: isManualLocation ?? this.isManualLocation,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      city: city ?? this.city,
      country: country ?? this.country,
      method: method ?? this.method,
      times: times ?? this.times,
      nextPrayerKey: nextPrayerKey ?? this.nextPrayerKey,
      nextPrayerTime: nextPrayerTime ?? this.nextPrayerTime,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      error: clearError ? null : (error ?? this.error),
      now: now ?? this.now,
    );
  }
}

/// Shared location + prayer times source used by Home, Prayer and Qibla screens.
class PrayerNotifier extends StateNotifier<PrayerState> {
  static const double defaultLatitude = 21.3891;
  static const double defaultLongitude = 39.8579;

  Timer? _timer;
  DateTime? _tomorrowFajr;

  PrayerNotifier() : super(PrayerState(now: DateTime.now())) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      HijriCalendar.setLocal('ar');
    } catch (_) {}
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());

    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('latitude');
    final lon = prefs.getDouble('longitude');
    final city = prefs.getString('city') ?? '';
    final country = prefs.getString('country') ?? '';
    final manual = prefs.getBool('isManualLocation') ?? false;

    if (lat != null && lon != null) {
      state = state.copyWith(
        latitude: lat,
        longitude: lon,
        city: city,
        country: country,
        isManualLocation: manual,
        loading: true,
        clearError: true,
      );
      await _recalculate();
    } else {
      await refreshLocation();
    }
  }

  Future<void> refreshLocation() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('خدمة الموقع غير مفعلة على الجهاز');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('إذن الوصول للموقع مرفوض');
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('latitude', position.latitude);
      await prefs.setDouble('longitude', position.longitude);
      await prefs.setString('city', '');
      await prefs.setString('country', '');
      await prefs.setBool('isManualLocation', false);

      state = state.copyWith(
        latitude: position.latitude,
        longitude: position.longitude,
        city: '',
        country: '',
        isManualLocation: false,
        clearError: true,
      );
      await _recalculate();
    } catch (e) {
      final message = _friendlyError(e);
      if (state.hasLocation) {
        state = state.copyWith(loading: false, error: message);
        _updateNext(DateTime.now());
      } else {
        await _applyLocation(
          latitude: defaultLatitude,
          longitude: defaultLongitude,
          city: 'مكة المكرمة',
          country: 'السعودية',
          manual: false,
          error: '$message — تم استخدام مكة المكرمة مؤقتاً',
        );
      }
    }
  }

  Future<void> setManualLocation({
    required double latitude,
    required double longitude,
    required String city,
    required String country,
  }) async {
    await _applyLocation(
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
      manual: true,
    );
  }

  Future<void> _applyLocation({
    required double latitude,
    required double longitude,
    required String city,
    required String country,
    required bool manual,
    String? error,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('latitude', latitude);
    await prefs.setDouble('longitude', longitude);
    await prefs.setString('city', city);
    await prefs.setString('country', country);
    await prefs.setBool('isManualLocation', manual);

    state = state.copyWith(
      latitude: latitude,
      longitude: longitude,
      city: city,
      country: country,
      isManualLocation: manual,
      loading: true,
      error: error,
      clearError: error == null,
    );
    await _recalculate();
    if (error != null) {
      state = state.copyWith(error: error);
    }
  }

  String _friendlyError(Object error) {
    final text = error.toString();
    if (text.contains('خدمة الموقع')) return 'خدمة الموقع غير مفعلة على الجهاز';
    if (text.contains('إذن')) return 'إذن الوصول للموقع مرفوض';
    if (text.toLowerCase().contains('timeout')) return 'انتهت مهلة تحديد الموقع';
    return 'تعذر تحديد الموقع الحالي';
  }

  Future<void> _recalculate() async {
    if (!state.hasLocation) {
      state = state.copyWith(loading: false, initialized: true);
      return;
    }
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final prayerTimes = PrayerTimeService.getPrayerTimes(
        latitude: state.latitude!,
        longitude: state.longitude!,
        date: now,
        method: state.method,
      );
      final times = PrayerTimeService.getPrayerTimesMap(prayerTimes);
      final tomorrow = PrayerTimeService.getPrayerTimes(
        latitude: state.latitude!,
        longitude: state.longitude!,
        date: today.add(const Duration(days: 1)),
        method: state.method,
      );
      _tomorrowFajr = tomorrow.fajr;
      state = state.copyWith(
        times: times,
        loading: false,
        initialized: true,
        clearError: true,
        now: now,
      );
      _updateNext(now);
    } catch (_) {
      state = state.copyWith(
        loading: false,
        initialized: true,
        error: 'تعذر حساب مواقيت الصلاة',
        now: DateTime.now(),
      );
    }
  }

  void _tick() {
    if (!state.initialized || state.times.isEmpty) return;
    _updateNext(DateTime.now());
  }

  void _updateNext(DateTime now) {
    const keys = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    String nextKey = 'Fajr';
    DateTime? nextTime;
    for (final key in keys) {
      final time = state.times[key];
      if (time != null && time.isAfter(now)) {
        nextKey = key;
        nextTime = time;
        break;
      }
    }
    if (nextTime == null && _tomorrowFajr != null) {
      nextKey = 'Fajr';
      nextTime = _tomorrowFajr;
    }
    if (nextTime == null) return;
    final remaining = nextTime.difference(now);
    state = state.copyWith(
      nextPrayerKey: nextKey,
      nextPrayerTime: nextTime,
      timeRemaining: remaining.isNegative ? Duration.zero : remaining,
      now: now,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final prayerProvider =
    StateNotifierProvider<PrayerNotifier, PrayerState>((ref) {
  return PrayerNotifier();
});
