import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late SpotRemoteDataSource dataSource;

  /// Writes a spot document created [minutesAgo] before `fixedNow`.
  Future<void> addSpot(
    String id, {
    required int minutesAgo,
    String category = 'cafe',
    String authorId = 'u1',
    double lat = 48.8566,
    double lng = 2.3522,
  }) {
    final date = fixedNow.subtract(Duration(minutes: minutesAgo));
    return firestore.collection('spots').doc(id).set({
      'authorId': authorId,
      'authorName': 'Alice',
      'title': 'Spot $id',
      'description': '',
      'category': category,
      'address': 'Paris',
      'geo': GeoFirePoint(GeoPoint(lat, lng)).data,
      'createdAt': Timestamp.fromDate(date),
      'updatedAt': Timestamp.fromDate(date),
    });
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    dataSource = SpotRemoteDataSource(firestore);
  });

  test('watchLatest orders by createdAt desc and limits', () async {
    await addSpot('old', minutesAgo: 30);
    await addSpot('new', minutesAgo: 1);
    await addSpot('mid', minutesAgo: 10);

    final dtos = await dataSource.watchLatest(limit: 2).first;

    expect(dtos.map((d) => d.id), ['new', 'mid']);
  });

  test('watchLatest filters by category', () async {
    await addSpot('cafe', minutesAgo: 1);
    await addSpot('park', minutesAgo: 2, category: 'park');

    final dtos = await dataSource
        .watchLatest(limit: 10, category: 'park')
        .first;

    expect(dtos.map((d) => d.id), ['park']);
  });

  test('watchById emits null for a missing document', () async {
    expect(await dataSource.watchById('missing').first, isNull);
  });

  test('watchByAuthor keeps only the author spots', () async {
    await addSpot('mine', minutesAgo: 1);
    await addSpot('theirs', minutesAgo: 2, authorId: 'u2');

    final dtos = await dataSource.watchByAuthor('u1').first;

    expect(dtos.map((d) => d.id), ['mine']);
  });

  test('fetchWithin keeps spots inside the radius only', () async {
    await addSpot('paris', minutesAgo: 1); // center
    await addSpot('versailles', minutesAgo: 2, lat: 48.8049, lng: 2.1204);

    final dtos = await dataSource.fetchWithin(
      lat: 48.8566,
      lng: 2.3522,
      radiusKm: 5,
    );

    expect(dtos.map((d) => d.id), ['paris']);
  });
}
