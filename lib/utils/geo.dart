import 'dart:math';

/// Точка на карті в градусах.
typedef GeoPoint = ({double latitude, double longitude});

/// Відстань між двома точками за формулою гаверсинуса, у метрах.
double distanceMeters(GeoPoint a, GeoPoint b) {
  const earthRadius = 6371000.0;
  double rad(double degrees) => degrees * pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLon = rad(b.longitude - a.longitude);
  final h =
      pow(sin(dLat / 2), 2) +
      cos(rad(a.latitude)) * cos(rad(b.latitude)) * pow(sin(dLon / 2), 2);
  return 2 * earthRadius * asin(sqrt(h));
}
