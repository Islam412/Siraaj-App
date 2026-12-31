import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/providers/prayer_providers.dart';
import '../../../core/content/content_providers.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/responsive/responsive.dart';
import '../../prayer/data/cities_data.dart';
import '../services/heading_stream.dart';
import '../services/qibla_service.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen> {
  double _heading = 0.0;
  bool _hasHeading = false;
  bool _wasAligned = false;
  bool _manualMode = false;
  bool _sensorAvailable = false;
  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<MagnetometerEvent>? _magSub;
  StreamSubscription<double>? _webHeadingSub;

  void _applyHeading(double heading, double? accuracy,
      {bool fromSensor = false}) {
    if (!mounted) return;
    if (fromSensor && _manualMode) return;
    if (fromSensor) _sensorAvailable = true;
    final normalized = QiblaService.normalizeDegrees(heading);
    final bearing = ref.read(prayerProvider).qiblaDirection;
    if (bearing != null) {
      final aligned = QiblaService.isFacingQibla(
        heading: normalized,
        bearing: bearing,
      );
      if (aligned && !_wasAligned) {
        HapticFeedback.mediumImpact();
      }
      _wasAligned = aligned;
    }
    setState(() {
      _heading = normalized;
      _hasHeading = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _startCompass();
  }

  void _startCompass() {
    if (kIsWeb) {
      _startWebCompass();
      return;
    }
    try {
      final stream = FlutterCompass.events;
      if (stream != null) {
        _compassSub = stream.listen(
          (event) {
            final heading = event.heading;
            if (heading == null) return;
            _applyHeading(heading, event.accuracy, fromSensor: true);
          },
          onError: (_) => _startMagnetometerFallback(),
          cancelOnError: true,
        );
      } else {
        _startMagnetometerFallback();
      }
    } catch (_) {
      _startMagnetometerFallback();
    }
  }

  /// On the web we read `deviceorientation` (works on Android/Chrome mobile
  /// browsers). Desktop browsers without a compass sensor simply never emit,
  /// so the manual drag/slider below stays available for them.
  void _startWebCompass() {
    try {
      _webHeadingSub = webDeviceHeadingStream().listen(
        (heading) => _applyHeading(heading, null, fromSensor: true),
        onError: (_) {},
        cancelOnError: false,
      );
    } catch (_) {
      // Manual rotation remains available.
    }
  }

  void _startMagnetometerFallback() {
    if (_magSub != null || !mounted) return;
    try {
      _magSub = magnetometerEventStream().listen(
        (event) {
          var heading = math.atan2(event.y, event.x) * 180 / math.pi;
          heading = (heading + 360) % 360;
          _applyHeading(heading, null, fromSensor: true);
        },
        onError: (_) {
          if (mounted) setState(() => _hasHeading = false);
        },
        cancelOnError: true,
      );
    } catch (_) {
      if (mounted) setState(() => _hasHeading = false);
    }
  }

  void _setManualHeading(double value) {
    _manualMode = true;
    _applyHeading(value, null);
  }

  void _resetToSensor() {
    setState(() {
      _manualMode = false;
      if (!_sensorAvailable) _hasHeading = false;
    });
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    _magSub?.cancel();
    _webHeadingSub?.cancel();
    super.dispose();
  }

  Future<void> _pickCity() async {
    final content = ref.read(contentProvider);
    final cities = content.loaded && content.cities.isNotEmpty
        ? citiesFromMaps(content.cities)
        : CitiesData.cities;
    final selected = await showModalBottomSheet<CityData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.surface
          : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        final text = AppColors.text;
        final muted = AppColors.muted;
        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Responsive.sheetWidth(sheetContext, max: 640),
              ),
              child: SizedBox(
                height: Responsive.sheetHeight(sheetContext,
                    fraction: 0.66, max: 580),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 12, 6),
                      child: Row(
                        children: [
                          Icon(Icons.location_city_rounded,
                              color: AppColors.accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              context.l10n.t('اختر مدينتك لتحديد القبلة',
                                  'Choose your city to set Qibla direction'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.amiri(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: text,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: Icon(Icons.close_rounded, color: muted),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.builder(
                        itemCount: cities.length,
                        itemBuilder: (context, index) {
                          final city = cities[index];
                          return ListTile(
                            leading: Icon(Icons.location_on_rounded,
                                color: AppColors.accent),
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
                            onTap: () => Navigator.pop(sheetContext, city),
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
      },
    );
    if (selected == null || !mounted) return;
    await ref.read(prayerProvider.notifier).setManualLocation(
          latitude: selected.latitude,
          longitude: selected.longitude,
          city: selected.name,
          country: selected.country,
        );
  }

  @override
  Widget build(BuildContext context) {
    final prayer = ref.watch(prayerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = AppColors.scaffoldColor;
    final surface = AppColors.surface;
    final text = AppColors.text;
    final muted = AppColors.muted;
    final gold = AppColors.accent;
    final blue = AppColors.primary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.appBar : blue,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        centerTitle: true,
        title: const ResponsiveAppBarTitle(
          title: 'اتجاه القبلة',
          fontSize: 21,
        ),
      ),
      body: !prayer.initialized || (prayer.loading && !prayer.hasLocation)
          ? Center(child: CircularProgressIndicator(color: gold))
          : prayer.hasLocation
              ? _buildContent(
                  context,
                  prayer,
                  isDark,
                  surface,
                  text,
                  muted,
                  gold,
                  blue,
                )
              : _buildNeedLocation(
                  context, prayer, isDark, text, muted, gold, blue),
    );
  }

  Widget _buildNeedLocation(
    BuildContext context,
    PrayerState prayer,
    bool isDark,
    Color text,
    Color muted,
    Color gold,
    Color blue,
  ) {
    final surface = AppColors.surface;
    return Center(
      child: SingleChildScrollView(
        padding: Responsive.pageInsets(context, top: 22, bottom: 22),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: gold.withValues(alpha: 0.35)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.explore_off_rounded, size: 46, color: gold),
              ),
              const SizedBox(height: 14),
              Text(
                context.l10n.t('نحتاج موقعك لحساب اتجاه القبلة بدقة',
                    'We need your location to calculate Qibla accurately'),
                textAlign: TextAlign.center,
                style: AppText.amiri(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                prayer.error ?? 'اسمح بالوصول للموقع أو اختر مدينتك يدوياً.',
                textAlign: TextAlign.center,
                style:
                    AppText.amiri(fontSize: 14, color: muted, height: 1.6),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () =>
                        ref.read(prayerProvider.notifier).refreshLocation(),
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: Text(
                      context.l10n.t('تحديد موقعي', 'Use my location'),
                      style: AppText.amiri(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22)),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pickCity,
                    icon: const Icon(Icons.location_city_rounded, size: 18),
                    label: Text(
                      context.l10n.t('اختيار مدينة', 'Choose a city'),
                      style: AppText.amiri(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: gold,
                      side: BorderSide(color: gold.withValues(alpha: 0.7)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22)),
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

  Widget _buildContent(
    BuildContext context,
    PrayerState prayer,
    bool isDark,
    Color surface,
    Color text,
    Color muted,
    Color gold,
    Color blue,
  ) {
    final bearing = prayer.qiblaDirection ?? 0.0;
    final heading = _hasHeading ? _heading : 0.0;
    final aligned = _hasHeading &&
        QiblaService.isFacingQibla(heading: heading, bearing: bearing);
    final diff = QiblaService.angleDifference(heading, bearing).abs();
    final distance = prayer.distanceToKaaba ?? 0.0;

    return SingleChildScrollView(
      padding: Responsive.pageInsets(context, top: 14, bottom: 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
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
                    Icon(Icons.mosque_rounded,
                        color: AppColors.accentSoft, size: 32),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.t('القبلة من الشمال', 'Qibla from North'),
                      style: AppText.amiri(
                        fontSize: 15,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      '${bearing.toStringAsFixed(1)}°',
                      style: AppText.amiri(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      prayer.isManualLocation && prayer.city.isNotEmpty
                          ? '${prayer.city}، ${prayer.country}'
                          : 'موقعك الحالي: ${prayer.latitude!.toStringAsFixed(2)}، ${prayer.longitude!.toStringAsFixed(2)}',
                      textAlign: TextAlign.center,
                      style: AppText.amiri(
                          fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOut,
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: (aligned
                          ? Colors.green
                          : (_hasHeading ? blue : Colors.orange))
                      .withValues(alpha: isDark ? 0.24 : 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: aligned
                        ? Colors.green
                        : (_hasHeading ? blue : Colors.orange)
                            .withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      aligned
                          ? Icons.check_circle_rounded
                          : (_hasHeading
                              ? Icons.rotate_right_rounded
                              : Icons.screen_rotation_alt_rounded),
                      color: aligned
                          ? Colors.green
                          : (_hasHeading ? blue : Colors.orange),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        aligned
                            ? context.l10n.t('أنت تواجه القبلة الآن ✅',
                                'You are facing the Qibla ✅')
                            : _hasHeading
                                ? context.l10n.t(
                                    'أدِر الهاتف حتى تصل علامة الكعبة الذهبية إلى الأعلى (تبقّى ${diff.toStringAsFixed(0)}°)',
                                    'Rotate until the golden Kaaba reaches the top (${diff.toStringAsFixed(0)}° left)',
                                  )
                                : context.l10n.t(
                                    'البوصلة غير متاحة على هذا الجهاز — استخدم الزاوية من الشمال الظاهرة على الدائرة',
                                    'Compass unavailable on this device — use the angle from North shown on the dial',
                                  ),
                        style: AppText.amiri(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color:
                              AppColors.text,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final size = math.min(constraints.maxWidth, 330.0);
                  return SizedBox(
                    width: size,
                    height: size,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanDown: (details) {
                        final center = Offset(size / 2, size / 2);
                        final delta = details.localPosition - center;
                        final angle = (math.atan2(delta.dx, -delta.dy) *
                                    180 /
                                    math.pi +
                                360) %
                            360;
                        _setManualHeading(angle);
                      },
                      onPanUpdate: (details) {
                        final center = Offset(size / 2, size / 2);
                        final delta = details.localPosition - center;
                        final angle = (math.atan2(delta.dx, -delta.dy) *
                                    180 /
                                    math.pi +
                                360) %
                            360;
                        _setManualHeading(angle);
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          _SmoothQiblaCompass(
                            size: size,
                            heading: heading,
                            bearing: bearing,
                            isDark: isDark,
                            hasHeading: _hasHeading,
                          ),
                          Positioned(
                            top: 0,
                            child: Icon(
                              Icons.arrow_drop_up_rounded,
                              size: 38,
                              color: aligned
                                  ? Colors.greenAccent
                                  : AppColors.accentLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.swipe_rounded, size: 18, color: muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _manualMode || !_hasHeading
                          ? context.l10n.t(
                              'اسحب البوصلة أو استخدم الشريط لتدوير اتجاه الهاتف يدوياً',
                              'Drag the compass or use the slider to rotate manually',
                            )
                          : context.l10n.t(
                              'اسحب البوصلة لتدوير اتجاه الهاتف يدوياً ومعايرة العقرب',
                              'Drag the compass to rotate manually and calibrate the needle',
                            ),
                      style: AppText.amiri(fontSize: 12, color: muted),
                    ),
                  ),
                  if (_manualMode && _sensorAvailable)
                    TextButton(
                      onPressed: _resetToSensor,
                      style: TextButton.styleFrom(
                        foregroundColor: gold,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 32),
                      ),
                      child: Text(
                        context.l10n.t('تلقائي', 'Auto'),
                        style: AppText.amiri(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: gold,
                  inactiveTrackColor: gold.withValues(alpha: 0.25),
                  thumbColor: gold,
                  overlayColor: gold.withValues(alpha: 0.15),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: ((_hasHeading ? _heading : 0) % 360),
                  min: 0,
                  max: 359,
                  divisions: 359,
                  label: '${(_hasHeading ? _heading : 0).round()}°',
                  onChanged: _setManualHeading,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _metricCard(
                      surface: surface,
                      isDark: isDark,
                      icon: Icons.place_rounded,
                      color: blue,
                      label: context.l10n.t('المسافة إلى الكعبة', 'Distance to Kaaba'),
                      value: '${distance.toStringAsFixed(0)} كم',
                      text: text,
                      muted: muted,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metricCard(
                      surface: surface,
                      isDark: isDark,
                      icon: Icons.explore_rounded,
                      color: gold,
                      label: _hasHeading
                          ? context.l10n.t('اتجاه الهاتف', 'Phone heading')
                          : context.l10n.t('حالة البوصلة', 'Compass status'),
                      value: _hasHeading
                          ? '${heading.toStringAsFixed(0)}°'
                          : 'غير متاحة',
                      text: text,
                      muted: muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _hasHeading
                          ? (_manualMode
                              ? 'أنت في وضع التدوير اليدوي: وجّه أعلى البوصلة نحو الشمال (0°) ثم أدِر البوصلة حتى تنطبق علامة الكعبة الذهبية على السهم العلوي. على الهاتف يمكنك استخدام البوصلة الحقيقية.'
                              : 'للحصول على أدق اتجاه: حرّك الهاتف على شكل رقم 8 مرة أو مرتين لمعايرة البوصلة، وابتعد عن المعادن والأجهزة المغناطيسية.')
                          : 'على الأجهزة التي بها بوصلة (هاتف) سيظهر اتجاه القبلة مباشرة أثناء دوران الهاتف. على الكمبيوتر يمكنك سحب البوصلة أو استخدام الشريط أعلاه لتدويرها يدوياً نحو الشمال.',
                      style: AppText.amiri(
                          fontSize: 12.5, color: muted, height: 1.6),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: prayer.loading
                              ? null
                              : () => ref
                                  .read(prayerProvider.notifier)
                                  .refreshLocation(),
                          icon: const Icon(Icons.my_location_rounded, size: 17),
                          label: Text(
                            context.l10n.t('تحديث الموقع', 'Refresh location'),
                            style:
                                AppText.amiri(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: blue,
                            foregroundColor: AppColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _pickCity,
                          icon:
                              const Icon(Icons.location_city_rounded, size: 17),
                          label: Text(
                            context.l10n.t('اختيار مدينة', 'Choose a city'),
                            style:
                                AppText.amiri(fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: gold,
                            side:
                                BorderSide(color: gold.withValues(alpha: 0.7)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (prayer.error != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        Colors.orange.withValues(alpha: isDark ? 0.18 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.orange.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: Colors.orange, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          prayer.error!,
                          style:
                              AppText.amiri(fontSize: 12.5, color: muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricCard({
    required Color surface,
    required bool isDark,
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    required Color text,
    required Color muted,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: AppText.amiri(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: text,
              ),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.amiri(fontSize: 11.5, color: muted),
          ),
        ],
      ),
    );
  }
}

/// Smoothly animates the compass heading (shortest direction) so the dial
/// and Qibla marker glide towards the correct direction instead of jumping.
class _SmoothQiblaCompass extends StatefulWidget {
  final double size;
  final double heading;
  final double bearing;
  final bool isDark;
  final bool hasHeading;

  const _SmoothQiblaCompass({
    required this.size,
    required this.heading,
    required this.bearing,
    required this.isDark,
    required this.hasHeading,
  });

  @override
  State<_SmoothQiblaCompass> createState() => _SmoothQiblaCompassState();
}

class _SmoothQiblaCompassState extends State<_SmoothQiblaCompass> {
  double _targetAngle = 0;

  @override
  void initState() {
    super.initState();
    _targetAngle = widget.heading;
  }

  @override
  void didUpdateWidget(covariant _SmoothQiblaCompass oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.heading != oldWidget.heading) {
      final current = ((_targetAngle % 360) + 360) % 360;
      final delta = ((widget.heading - current + 540) % 360) - 180;
      _targetAngle += delta;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: _targetAngle),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          final smoothHeading = ((value % 360) + 360) % 360;
          return CustomPaint(
            size: Size.square(widget.size),
            painter: _QiblaCompassPainter(
              heading: smoothHeading,
              bearing: widget.bearing,
              isDark: widget.isDark,
              hasHeading: widget.hasHeading,
            ),
          );
        },
      ),
    );
  }
}

class _QiblaCompassPainter extends CustomPainter {
  final double heading;
  final double bearing;
  final bool isDark;
  final bool hasHeading;

  const _QiblaCompassPainter({
    required this.heading,
    required this.bearing,
    required this.isDark,
    required this.hasHeading,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    final dialColor = AppColors.surface;
    final rimColor = AppColors.accent;
    final veryLight = AppColors.muted;

    canvas.drawCircle(center, radius, Paint()..color = dialColor);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = rimColor.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      center,
      radius - 10,
      Paint()
        ..color = rimColor.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Degree ticks rotate with device heading so north stays true.
    for (int deg = 0; deg < 360; deg += 5) {
      final angle = (deg - heading) * math.pi / 180 - math.pi / 2;
      final isMain = deg % 30 == 0;
      final isMid = deg % 15 == 0;
      final len = isMain ? 15.0 : (isMid ? 10.0 : 5.0);
      final outer = Offset(
        center.dx + (radius - 6) * math.cos(angle),
        center.dy + (radius - 6) * math.sin(angle),
      );
      final inner = Offset(
        center.dx + (radius - 6 - len) * math.cos(angle),
        center.dy + (radius - 6 - len) * math.sin(angle),
      );
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = isMain
              ? rimColor
              : veryLight.withValues(alpha: isMid ? 0.65 : 0.35)
          ..strokeWidth = isMain ? 2.2 : 1.1
          ..strokeCap = StrokeCap.round,
      );
    }

    // Cardinal directions.
    final cardinals = [
      ('N', 0.0, AppColors.danger),
      ('E', 90.0, null),
      ('S', 180.0, null),
      ('W', 270.0, null),
    ];
    for (final item in cardinals) {
      final angle = (item.$2 - heading) * math.pi / 180 - math.pi / 2;
      final r = radius - 34;
      final pos = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: item.$1,
          style: TextStyle(
            color: item.$3 ?? (isDark ? Colors.white : AppColors.muted),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // Qibla direction needle + Kaaba marker.
    final qiblaAngle = (bearing - heading) * math.pi / 180 - math.pi / 2;
    final onTarget = hasHeading &&
        QiblaService.isFacingQibla(heading: heading, bearing: bearing);
    final needleColor = onTarget ? Colors.green : rimColor;
    final dir = Offset(math.cos(qiblaAngle), math.sin(qiblaAngle));
    final perp = Offset(-dir.dy, dir.dx);
    final qiblaPoint = center + dir * (radius - 54);
    final needleTip = center + dir * (radius - 96);
    final needleBase = center + dir * (radius - 124);
    final needleShaft = center + dir * (radius - 134);
    canvas.drawLine(
      center,
      needleShaft,
      Paint()
        ..color = needleColor
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    final needlePath = Path()
      ..moveTo(needleTip.dx, needleTip.dy)
      ..lineTo((needleBase + perp * 11).dx, (needleBase + perp * 11).dy)
      ..lineTo((needleBase - perp * 11).dx, (needleBase - perp * 11).dy)
      ..close();
    canvas.drawPath(needlePath, Paint()..color = needleColor);

    // Glow around the Kaaba marker.
    canvas.drawCircle(
      qiblaPoint,
      25,
      Paint()
        ..color = needleColor.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(qiblaPoint, 19, Paint()..color = AppColors.text);
    canvas.drawCircle(
      qiblaPoint,
      19,
      Paint()
        ..color = needleColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // Kaaba gold band.
    final bandRect = Rect.fromCenter(center: qiblaPoint, width: 26, height: 6);
    canvas.drawRect(bandRect, Paint()..color = AppColors.accentLight);
    canvas.drawCircle(qiblaPoint, 3, Paint()..color = AppColors.accentLight);

    // Center hub.
    canvas.drawCircle(
        center,
        28,
        Paint()
          ..color = isDark ? AppColors.primaryDark : AppColors.surfaceAlt);
    canvas.drawCircle(
      center,
      28,
      Paint()
        ..color = rimColor.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(center, 9, Paint()..color = rimColor);

    // Small top marker for device heading.
    final topPoint = Offset(center.dx, center.dy - radius);
    final topPath = Path()
      ..moveTo(topPoint.dx, topPoint.dy + 10)
      ..lineTo(topPoint.dx - 9, topPoint.dy + 28)
      ..lineTo(topPoint.dx + 9, topPoint.dy + 28)
      ..close();
    canvas.drawPath(topPath, Paint()..color = rimColor);
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassPainter oldDelegate) {
    return oldDelegate.heading != heading ||
        oldDelegate.bearing != bearing ||
        oldDelegate.isDark != isDark ||
        oldDelegate.hasHeading != hasHeading;
  }
}
