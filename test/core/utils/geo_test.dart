import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/utils/geo.dart';

void main() {
  const paris = GeoPosition(48.8566, 2.3522);
  const lyon = GeoPosition(45.7640, 4.8357);

  test('haversine distance between Paris and Lyon is about 392 km', () {
    expect(haversineKm(paris, lyon), closeTo(392, 1));
  });

  test('distance is symmetric', () {
    expect(haversineKm(paris, lyon), haversineKm(lyon, paris));
  });

  test('distance to itself is zero', () {
    expect(haversineKm(paris, paris), 0);
  });
}
