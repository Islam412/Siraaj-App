import 'dart:math';

class QiblaService {
  static const double kaabaLatitude = 21.4225;
  static const double kaabaLongitude = 39.8262;

  /// Great-circle initial bearing (clockwise from true north) from the user's
  /// position towards the Kaaba.
  static double calculateQiblaDirection(double userLatitude, double userLongitude) {
    final lat1 = _toRadians(userLatitude);
    final lon1 = _toRadians(userLongitude);
    final lat2 = _toRadians(kaabaLatitude);
    final lon2 = _toRadians(kaabaLongitude);
    final deltaLon = lon2 - lon1;
    final y = sin(deltaLon) * cos(lat2);
    final x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLon);
    final bearing = atan2(y, x);
    final degrees = _toDegrees(bearing);
    return (degrees + 360) % 360;
  }

  static double calculateDistance(double userLatitude, double userLongitude) {
    const earthRadius = 6371.0;
    final lat1 = _toRadians(kaabaLatitude);
    final lon1 = _toRadians(kaabaLongitude);
    final lat2 = _toRadians(userLatitude);
    final lon2 = _toRadians(userLongitude);
    final deltaLat = lat2 - lat1;
    final deltaLon = lon2 - lon1;
    final a = sin(deltaLat / 2) * sin(deltaLat / 2) + cos(lat1) * cos(lat2) * sin(deltaLon / 2) * sin(deltaLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  /// Normalizes any angle to the [0, 360) range.
  static double normalizeDegrees(double angle) {
    final value = angle % 360;
    return value < 0 ? value + 360 : value;
  }

  /// Signed shortest difference from [bearing] to [heading] in (-180, 180].
  static double angleDifference(double heading, double bearing) {
    return ((heading - bearing + 540) % 360) - 180;
  }

  /// Angle of the Qibla marker clockwise from the top of the compass dial
  /// given the device [heading] (0 = north) and Qibla [bearing].
  static double relativeQiblaAngle({
    required double heading,
    required double bearing,
  }) {
    return normalizeDegrees(bearing - heading);
  }

  /// True when the device is pointing within [tolerance] degrees of the Qibla.
  static bool isFacingQibla({
    required double heading,
    required double bearing,
    double tolerance = 5.0,
  }) {
    return angleDifference(heading, bearing).abs() <= tolerance;
  }

  static double _toRadians(double degrees) => degrees * pi / 180.0;
  static double _toDegrees(double radians) => radians * 180.0 / pi;
}
