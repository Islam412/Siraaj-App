import 'package:flutter_test/flutter_test.dart';

import 'package:siraaj/core/providers/prayer_providers.dart';
import 'package:siraaj/features/prayer/services/prayer_time_service.dart';
import 'package:siraaj/features/qibla/services/qibla_service.dart';

void main() {
  test('qibla bearing and distance from Cairo are computed correctly', () {
    final bearing = QiblaService.calculateQiblaDirection(30.0444, 31.2357);
    expect(bearing, greaterThan(130));
    expect(bearing, lessThan(142));
    final distance = QiblaService.calculateDistance(30.0444, 31.2357);
    expect(distance, greaterThan(1150));
    expect(distance, lessThan(1300));
  });

  test('qibla bearing from Makkah is close to zero', () {
    final bearing = QiblaService.calculateQiblaDirection(21.4225, 39.8262);
    expect(bearing, lessThan(1));
  });

  test('prayer times are generated and ordered for Makkah', () {
    final times = PrayerTimeService.getPrayerTimesMap(
      PrayerTimeService.getPrayerTimes(
        latitude: 21.3891,
        longitude: 39.8579,
        date: DateTime(2026, 12, 19),
      ),
    );
    expect(times.length, 6);
    expect(times['Fajr']!.isBefore(times['Dhuhr']!), isTrue);
    expect(times['Dhuhr']!.isBefore(times['Asr']!), isTrue);
    expect(times['Asr']!.isBefore(times['Maghrib']!), isTrue);
    expect(times['Maghrib']!.isBefore(times['Isha']!), isTrue);
  });

  test('shared prayer state exposes qibla bearing and both calendars', () {
    final state = PrayerState(
      initialized: true,
      latitude: 30.0444,
      longitude: 31.2357,
      now: DateTime(2026, 12, 19, 12),
    );
    expect(state.hasLocation, isTrue);
    expect(state.qiblaDirection, isNotNull);
    expect(state.distanceToKaaba! > 1000, isTrue);
    expect(state.gregorianDateLabel, contains('2026'));
    expect(state.hijriDateLabel, isNotEmpty);
    expect(state.hijriDateLabel, contains('هـ'));
  });

  test('qibla relative angle wraps across north correctly', () {
    expect(
      QiblaService.relativeQiblaAngle(heading: 350, bearing: 10),
      closeTo(20, 0.001),
    );
    expect(
      QiblaService.relativeQiblaAngle(heading: 10, bearing: 350),
      closeTo(340, 0.001),
    );
    expect(QiblaService.normalizeDegrees(-10), closeTo(350, 0.001));
    expect(QiblaService.normalizeDegrees(720), closeTo(0, 0.001));
  });

  test('qibla alignment tolerance handles the 0/360 boundary', () {
    expect(
      QiblaService.isFacingQibla(heading: 358, bearing: 2),
      isTrue,
    );
    expect(
      QiblaService.isFacingQibla(heading: 350, bearing: 10),
      isFalse,
    );
    expect(
      QiblaService.angleDifference(5, 355),
      closeTo(10, 0.001),
    );
    expect(
      QiblaService.angleDifference(355, 5),
      closeTo(-10, 0.001),
    );
  });
}
