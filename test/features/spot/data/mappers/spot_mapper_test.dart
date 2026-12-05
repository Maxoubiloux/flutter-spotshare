import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/data/dtos/spot_dto.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

import '../../../../helpers/fixtures.dart';

/// A Firestore document as the SDK returns it.
Map<String, dynamic> _json({String category = 'viewpoint'}) => {
  'id': 's1',
  'authorId': 'u1',
  'authorName': 'Alice',
  'title': 'Sacré-Cœur',
  'description': 'Vue sur Paris',
  'category': category,
  'address': '35 Rue du Chevalier de la Barre, Paris',
  'geo': {'geohash': 'u09wj', 'geopoint': const GeoPoint(48.8867, 2.3431)},
  'tags': ['sunset'],
  'photoUrls': ['https://example.com/1.jpg'],
  'thumbUrl': 'https://example.com/thumb.jpg',
  'ratingAvg': 4, // int in Firestore when the average is round
  'ratingCount': 2,
  'likesCount': 5,
  'commentsCount': 1,
  'createdAt': Timestamp.fromDate(fixedNow),
  'updatedAt': Timestamp.fromDate(fixedNow),
};

void main() {
  test('dto to entity maps geo and category', () {
    final spot = SpotDto.fromJson(_json()).toEntity();

    expect(spot.lat, 48.8867);
    expect(spot.lng, 2.3431);
    expect(spot.category, SpotCategory.viewpoint);
    expect(spot.ratingAvg, 4.0);
    expect(spot.createdAt.isAtSameMomentAs(fixedNow), isTrue);
    expect(spot.isPendingSync, isFalse);
  });

  test('unknown category falls back to other', () {
    final spot = SpotDto.fromJson(_json(category: 'museum')).toEntity();

    expect(spot.category, SpotCategory.other);
  });

  test('a pending server timestamp does not break parsing', () {
    final json = _json()..['createdAt'] = null;

    expect(() => SpotDto.fromJson(json), returnsNormally);
  });

  test('toJson drops the id, which is the document id', () {
    final json = SpotDto.fromJson(_json()).toJson();

    expect(json.containsKey('id'), isFalse);
    expect(json['geo'], isA<Map<String, dynamic>>());
  });

  group('through Drift', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('row to entity decodes photo lists', () async {
      await db.spotDao.upsert(SpotDto.fromJson(_json()).toCompanion(fixedNow));

      final spot = (await db.spotDao.getAll()).single.toEntity();

      expect(spot.photoUrls, ['https://example.com/1.jpg']);
      expect(spot.tags, ['sunset']);
      expect(spot.localPhotoPaths, isEmpty);
    });

    test('entity to row round-trips and computes the geohash', () async {
      final pending = fakeSpot.copyWith(
        localPhotoPaths: ['/tmp/a.jpg'],
        isPendingSync: true,
      );
      await db.spotDao.upsert(pending.toCompanion(fixedNow));

      final row = (await db.spotDao.getAll()).single;

      expect(row.geohash, startsWith('u09')); // Paris
      expect(row.toEntity().localPhotoPaths, ['/tmp/a.jpg']);
      expect(row.toEntity().isPendingSync, isTrue);
    });
  });
}
