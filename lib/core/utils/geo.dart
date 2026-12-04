// Pure Dart: usable from the domain layer.
import 'dart:math' as math;

/// A latitude / longitude pair in decimal degrees.
class GeoPosition {
  const GeoPosition(this.lat, this.lng);
  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is GeoPosition && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);

  @override
  String toString() => 'GeoPosition($lat, $lng)';
}

const _earthRadiusKm = 6371.0;

/// Great-circle distance in kilometres (haversine formula).
///
/// Treats the Earth as a sphere: error < 0.5 %, plenty for "spots near me".
double haversineKm(GeoPosition a, GeoPosition b) {
  final dLat = _toRadians(b.lat - a.lat);
  final dLng = _toRadians(b.lng - a.lng);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_toRadians(a.lat)) *
          math.cos(_toRadians(b.lat)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * _earthRadiusKm * math.asin(math.sqrt(h));
}

double _toRadians(double degrees) => degrees * math.pi / 180;
