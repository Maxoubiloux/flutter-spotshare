import 'dart:async';

import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';
import 'package:uuid/uuid.dart';

/// In-memory [SpotRepository], seeded with demo spots around Paris.
///
/// Lets the feed, detail, map and dashboard screens be built before the real
/// Firestore + Drift repository (F13) exists. Nothing is persisted: a restart
/// brings the demo data back.
class FakeSpotRepository implements SpotRepository {
  // `this._uuid` is still passed as `uuid:` by callers (private named
  // parameters, Dart 3.12+).
  FakeSpotRepository({
    this._uuid = const Uuid(),
    DateTime Function() clock = DateTime.now,
    List<Spot>? seed,
  }) : _clock = clock {
    for (final spot in seed ?? buildDemoSpots(clock())) {
      _spots[spot.id] = spot;
    }
  }

  /// Author of the spots created here: same uid as the auth stub.
  static const currentUserId = 'dev-user';
  static const currentUserName = 'Dev User';

  final Uuid _uuid;
  final DateTime Function() _clock;
  final _spots = <String, Spot>{};

  /// Ticks after every write so that every open `watch*` stream re-reads.
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Spot>> watchFeed({required int limit, SpotCategory? category}) =>
      _watch(
        () => _newestFirst(
          _spots.values.where(
            (s) => category == null || s.category == category,
          ),
        ).take(limit).toList(),
      );

  @override
  Stream<Spot?> watchSpot(String id) => _watch(() => _spots[id]);

  @override
  Stream<List<Spot>> watchByAuthor(String authorId) => _watch(
    () => _newestFirst(_spots.values.where((s) => s.authorId == authorId)),
  );

  @override
  Future<Result<List<Spot>>> getNearby({
    required GeoPosition center,
    required double radiusKm,
  }) async {
    final nearby =
        _spots.values
            .where((s) => haversineKm(center, s.position) <= radiusKm)
            .toList()
          ..sort(
            (a, b) => haversineKm(
              center,
              a.position,
            ).compareTo(haversineKm(center, b.position)),
          );
    return Success(nearby);
  }

  @override
  Future<Result<Spot>> create(SpotDraft draft) async {
    final failure = SpotRules.validateDraft(draft);
    if (failure != null) return Err(failure);

    // No upload here: the local paths stand in for the download URLs.
    final photos = draft.localPhotoPaths;
    final spot = Spot(
      id: _uuid.v4(),
      authorId: currentUserId,
      authorName: currentUserName,
      title: draft.title.trim(),
      description: draft.description.trim(),
      category: draft.category,
      lat: draft.lat!, // non-null: checked by validateDraft
      lng: draft.lng!,
      address: draft.address,
      tags: draft.tags,
      photoUrls: photos,
      thumbUrl: photos.first,
      createdAt: _clock(),
    );
    _write(spot);
    return Success(spot);
  }

  @override
  Future<Result<Spot>> update(SpotDraft draft) async {
    final existing = draft.id == null ? null : _spots[draft.id];
    if (existing == null) return const Err(NotFoundFailure());

    final failure = SpotRules.validateDraft(draft);
    if (failure != null) return Err(failure);

    // The id is kept (not regenerated): an edition must not duplicate the spot.
    final photos = [...draft.photoUrls, ...draft.localPhotoPaths];
    final spot = existing.copyWith(
      title: draft.title.trim(),
      description: draft.description.trim(),
      category: draft.category,
      lat: draft.lat!,
      lng: draft.lng!,
      address: draft.address,
      tags: draft.tags,
      photoUrls: photos,
      thumbUrl: photos.first,
      updatedAt: _clock(),
    );
    _write(spot);
    return Success(spot);
  }

  @override
  Future<Result<void>> delete(String id) async {
    if (_spots.remove(id) == null) return const Err(NotFoundFailure());
    _changes.add(null);
    return const Success(null);
  }

  /// Nothing to undo: every write is applied at once in memory.
  @override
  Future<List<String>> discardLocalChanges(
    String id, {
    required bool neverPublished,
  }) async => const [];

  /// Closes the change notifier; called by the provider's `onDispose`.
  void dispose() => _changes.close();

  void _write(Spot spot) {
    _spots[spot.id] = spot;
    _changes.add(null);
  }

  /// Emits `read()` once on listen, then again after every write.
  ///
  /// A plain controller (rather than `async*`) subscribes to [_changes]
  /// synchronously on listen, so no write can be missed in between.
  Stream<T> _watch<T>(T Function() read) {
    StreamSubscription<void>? subscription;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        subscription = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () {
        subscription?.cancel();
        controller.close();
      },
    );
    return controller.stream;
  }

  static List<Spot> _newestFirst(Iterable<Spot> spots) =>
      spots.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

/// 12 demo spots (2 per category) around Paris, the newest one created at
/// [now] and each following one an hour older.
///
/// Public so that tests reuse the same data (`test/helpers/fixtures.dart`).
List<Spot> buildDemoSpots(DateTime now) {
  // (id, category, title, address, lat, lng)
  const seeds = [
    (
      'demo-cafe-1',
      SpotCategory.cafe,
      'Café Kitsuné',
      '2 Place de Valois, Paris',
      48.8638,
      2.3378,
    ),
    (
      'demo-cafe-2',
      SpotCategory.cafe,
      'Ten Belles',
      '10 Rue de la Grange aux Belles, Paris',
      48.8722,
      2.3633,
    ),
    (
      'demo-viewpoint-1',
      SpotCategory.viewpoint,
      'Parvis du Sacré-Cœur',
      '35 Rue du Chevalier de la Barre, Paris',
      48.8867,
      2.3431,
    ),
    (
      'demo-viewpoint-2',
      SpotCategory.viewpoint,
      'Trocadéro',
      'Place du Trocadéro, Paris',
      48.8616,
      2.2893,
    ),
    (
      'demo-streetart-1',
      SpotCategory.streetArt,
      'Rue Dénoyez',
      'Rue Dénoyez, Paris',
      48.8720,
      2.3780,
    ),
    (
      'demo-streetart-2',
      SpotCategory.streetArt,
      'Le Mur des Je t\'aime',
      'Square Jehan Rictus, Paris',
      48.8848,
      2.3387,
    ),
    (
      'demo-restaurant-1',
      SpotCategory.restaurant,
      'Bouillon Chartier',
      '7 Rue du Faubourg Montmartre, Paris',
      48.8719,
      2.3431,
    ),
    (
      'demo-restaurant-2',
      SpotCategory.restaurant,
      'Le Train Bleu',
      'Place Louis-Armand, Paris',
      48.8448,
      2.3735,
    ),
    (
      'demo-park-1',
      SpotCategory.park,
      'Buttes-Chaumont',
      '1 Rue Botzaris, Paris',
      48.8809,
      2.3828,
    ),
    (
      'demo-park-2',
      SpotCategory.park,
      'Jardin du Luxembourg',
      'Rue de Médicis, Paris',
      48.8462,
      2.3372,
    ),
    (
      'demo-other-1',
      SpotCategory.other,
      'Shakespeare and Company',
      '37 Rue de la Bûcherie, Paris',
      48.8526,
      2.3471,
    ),
    (
      'demo-other-2',
      SpotCategory.other,
      'Canal Saint-Martin',
      'Quai de Valmy, Paris',
      48.8710,
      2.3656,
    ),
  ];

  return [
    for (final (i, (id, category, title, address, lat, lng)) in seeds.indexed)
      Spot(
        id: id,
        // Half of the spots belong to the dev user, to fill the dashboard.
        authorId: i.isEven ? FakeSpotRepository.currentUserId : 'demo-user',
        authorName: i.isEven ? FakeSpotRepository.currentUserName : 'Demo User',
        title: title,
        description: 'Spot de démonstration : $title.',
        category: category,
        lat: lat,
        lng: lng,
        address: address,
        tags: [category.name, 'paris'],
        photoUrls: [
          'https://picsum.photos/seed/$id/1080/1920',
          'https://picsum.photos/seed/$id-2/1080/1920',
        ],
        thumbUrl: 'https://picsum.photos/seed/$id/400/400',
        // One spot plays a short video in the feed.
        videoUrl: i == 0
            ? 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4'
            : null,
        ratingAvg: 3.5 + (i % 3) * 0.5,
        ratingCount: 4 + i,
        likesCount: 10 * (i + 1),
        commentsCount: i % 4,
        createdAt: now.subtract(Duration(hours: i)),
      ),
  ];
}
