import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:spotshare/features/spot/data/dtos/spot_dto.dart';

/// Reads the `spots` collection of Firestore.
///
/// Lets Firestore exceptions through: the repository converts them.
class SpotRemoteDataSource {
  SpotRemoteDataSource(this._db);

  final FirebaseFirestore _db;

  /// Typed collection: every read returns [SpotDto] directly.
  CollectionReference<SpotDto> get _spots => _db
      .collection('spots')
      .withConverter(
        fromFirestore: (snapshot, _) => SpotDto.fromFirestore(snapshot),
        toFirestore: (dto, _) => dto.toJson(),
      );

  /// Newest spots first. With a [category], needs the composite index
  /// `category ASC, createdAt DESC` (firestore.indexes.json).
  Stream<List<SpotDto>> watchLatest({required int limit, String? category}) {
    Query<SpotDto> query = _spots;
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    return query
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(_dtos);
  }

  /// `null` when the document does not exist on the server (deleted).
  ///
  /// Offline, Firestore may answer "missing" from its local cache only
  /// because it never downloaded the document: such an answer proves
  /// nothing, so it is skipped instead of being read as a deletion.
  Stream<SpotDto?> watchById(String id) => _spots
      .doc(id)
      .snapshots()
      .where((snapshot) => snapshot.exists || !snapshot.metadata.isFromCache)
      .map((snapshot) => snapshot.data());

  /// Needs the composite index `authorId ASC, createdAt DESC`.
  Stream<List<SpotDto>> watchByAuthor(String authorId) => _spots
      .where('authorId', isEqualTo: authorId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(_dtos);

  /// Spots within [radiusKm] of a point, through geohash ranges.
  ///
  /// geoflutterfire_plus turns the circle into a few geohash prefixes,
  /// queries each range on `geo.geohash`, then drops the documents outside
  /// the circle (`strictMode`).
  Future<List<SpotDto>> fetchWithin({
    required double lat,
    required double lng,
    required double radiusKm,
  }) async {
    final snapshots = await GeoCollectionReference(_spots).fetchWithin(
      center: GeoFirePoint(GeoPoint(lat, lng)),
      radiusInKm: radiusKm,
      field: 'geo',
      geopointFrom: (dto) => dto.geo.geopoint,
      strictMode: true,
    );
    return [for (final s in snapshots) ?s.data()];
  }

  /// One read, without listening: `null` if the spot does not exist on the
  /// server. The Firestore cache is ignored: it cannot prove an absence.
  Future<SpotDto?> fetchById(String id) async =>
      (await _spots.doc(id).get(const GetOptions(source: Source.server)))
          .data();

  // Writes use the raw collection: `FieldValue.serverTimestamp()` is not a
  // value a typed [SpotDto] can hold.

  Future<void> create(String id, Map<String, dynamic> data) =>
      _db.collection('spots').doc(id).set(data);

  Future<void> update(String id, Map<String, dynamic> data) =>
      _db.collection('spots').doc(id).update(data);

  Future<void> delete(String id) => _spots.doc(id).delete();

  static List<SpotDto> _dtos(QuerySnapshot<SpotDto> snapshot) => [
    for (final doc in snapshot.docs) doc.data(),
  ];
}
