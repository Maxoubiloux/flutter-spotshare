import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

import '../../tool/seed_emulator.dart';
import '../helpers/fixtures.dart';

void main() {
  test('geohash matches geoflutterfire_plus for every demo spot', () {
    for (final spot in fakeSpots) {
      expect(
        geohash(spot.lat, spot.lng),
        GeoFirePoint(GeoPoint(spot.lat, spot.lng)).geohash,
        reason: spot.id,
      );
    }
  });
}
