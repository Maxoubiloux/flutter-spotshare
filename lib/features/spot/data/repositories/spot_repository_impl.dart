import 'dart:async';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/daos/spot_dao.dart';
import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/network/connectivity_service.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/dtos/spot_dto.dart';
import 'package:spotshare/features/spot/data/mappers/spot_draft_mapper.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';
import 'package:uuid/uuid.dart';

/// [SpotRepository] with Drift as the single source of truth.
///
/// Every `watch*` returns the **Drift** stream. While it is listened to, the
/// matching Firestore query runs in the background and copies each snapshot
/// into Drift, which in turn re-emits. Offline, Firestore is silent or fails
/// and the screen keeps showing the cache.
///
/// Known limit: list snapshots only add or update rows. A spot deleted on
/// the server leaves the cached lists once its detail page is opened
/// (`watchSpot`) or when the cache is purged: a missing spot in a
/// paginated query may simply be beyond the limit, so absence alone does not
/// prove a deletion.
class SpotRepositoryImpl implements SpotRepository {
  // Private named parameters (Dart 3.12+): callers pass `remote:`,
  // `local:`, etc.
  SpotRepositoryImpl({
    required this._remote,
    required this._local,
    required this._connectivity,
    required this._clock,
    required this._uuid,
    required this._currentAuthor,
    required this._outbox,
    required this._requestSync,
    this._onFeedRefreshed,
  });

  final SpotRemoteDataSource _remote;
  final SpotDao _local;
  final ConnectivityService _connectivity;
  final DateTime Function() _clock;
  final Uuid _uuid;

  /// The signed-in user, read when a spot is written.
  final AppUser? Function() _currentAuthor;
  final OutboxRepository _outbox;

  /// Starts sending the outbox, without waiting for it.
  final void Function() _requestSync;

  /// Called with the spots received from the server (image pre-loading).
  final void Function(List<Spot> spots)? _onFeedRefreshed;

  @override
  Stream<List<Spot>> watchFeed({required int limit, SpotCategory? category}) =>
      _cacheThenRefresh(
        local: _local
            .watchLatest(limit: limit, category: category?.name)
            .map(_entities),
        remote: _remote.watchLatest(limit: limit, category: category?.name),
        save: (dtos) async {
          await _saveAll(dtos);
          _onFeedRefreshed?.call([for (final dto in dtos) dto.toEntity()]);
        },
      );

  @override
  Stream<Spot?> watchSpot(String id) => _cacheThenRefresh(
    local: _local.watchById(id).map((row) => row?.toEntity()),
    remote: _remote.watchById(id),
    save: (dto) => dto == null ? _removeDeleted(id) : _saveAll([dto]),
  );

  @override
  Stream<List<Spot>> watchByAuthor(String authorId) => _cacheThenRefresh(
    local: _local.watchByAuthor(authorId).map(_entities),
    remote: _remote.watchByAuthor(authorId),
    save: _saveAll,
  );

  @override
  Future<Result<List<Spot>>> getNearby({
    required GeoPosition center,
    required double radiusKm,
  }) async {
    // Online: geohash query on Firestore, results cached for offline use.
    if (await _connectivity.isOnline) {
      try {
        final dtos = await _remote.fetchWithin(
          lat: center.lat,
          lng: center.lng,
          radiusKm: radiusKm,
        );
        await _saveAll(dtos);
        return Success(
          _byDistance([for (final d in dtos) d.toEntity()], center),
        );
      } on Exception {
        // Firestore unreachable despite the network: fall back to the cache.
      }
    }
    // Offline: every cached spot, filtered with the haversine distance.
    final rows = await _local.getAll();
    final nearby = [
      for (final row in rows)
        if (haversineKm(center, GeoPosition(row.lat, row.lng)) <= radiusKm)
          row.toEntity(),
    ];
    return Success(_byDistance(nearby, center));
  }

  /// The id is generated here: the server uses the same one, so sending the
  /// spot twice cannot create two spots.
  @override
  Future<Result<Spot>> create(SpotDraft draft) => _writeLocally((author) async {
    final now = _clock();
    final spot = Spot(
      id: _uuid.v4(),
      authorId: author.uid,
      authorName: author.displayName ?? author.email.split('@').first,
      title: draft.title,
      description: draft.description.trim(),
      category: draft.category,
      tags: draft.tags,
      address: draft.address,
      lat: draft.lat!,
      lng: draft.lng!,
      localPhotoPaths: draft.localPhotoPaths,
      createdAt: now,
      updatedAt: now,
      isPendingSync: true,
    );
    return (spot, PendingOpType.createSpot);
  }, draft);

  @override
  Future<Result<Spot>> update(SpotDraft draft) => _writeLocally((_) async {
    final row = await _local.watchById(draft.id!).first;
    if (row == null) throw const NotFoundFailure();
    // The edit button is hidden meanwhile: one waiting write per spot.
    if (row.isPendingSync) throw const ValidationFailure('spot-pending');
    final old = row.toEntity();
    final cover = draft.photoUrls.firstOrNull;
    final spot = old.copyWith(
      title: draft.title,
      description: draft.description.trim(),
      category: draft.category,
      tags: draft.tags,
      address: draft.address,
      lat: draft.lat!,
      lng: draft.lng!,
      photoUrls: draft.photoUrls,
      localPhotoPaths: draft.localPhotoPaths,
      // Same cover photo: same thumbnail.
      thumbUrl: cover == old.photoUrls.firstOrNull ? old.thumbUrl : cover,
      updatedAt: _clock(),
      isPendingSync: true,
    );
    return (spot, PendingOpType.updateSpot);
  }, draft);

  /// Common frame of [create] and [update]: writes the spot in the cache and
  /// the action in the outbox, then returns without waiting for the network.
  Future<Result<Spot>> _writeLocally(
    Future<(Spot, PendingOpType)> Function(AppUser author) build,
    SpotDraft draft,
  ) async {
    final author = _currentAuthor();
    if (author == null) return const Err(AuthFailure('signed-out'));
    try {
      final (spot, type) = await build(author);
      // Both or neither: a spot marked "pending" always has its action.
      await _local.transaction(() async {
        await _local.upsert(spot.toCompanion(_clock()));
        await _outbox.enqueue(
          PendingOp(
            id: _uuid.v4(),
            type: type,
            entityId: spot.id,
            uid: author.uid,
            payload: {
              ...draft.copyWith(description: spot.description).toJson(),
              'authorName': spot.authorName,
            },
            createdAt: _clock(),
          ),
        );
      });
      _requestSync();
      return Success(spot);
    } on Exception catch (e) {
      return Err(failureFrom(e));
    }
  }

  @override
  Future<List<String>> discardLocalChanges(
    String id, {
    required bool neverPublished,
  }) async {
    final row = await _local.watchById(id).first;
    if (row == null) return const [];
    if (neverPublished) {
      await _local.deleteById(id);
      return row.localPhotoPaths;
    }
    // No longer "pending": the server version may overwrite the row again.
    await _local.markSynced(
      id,
      photoUrls: row.photoUrls,
      thumbUrl: row.thumbUrl,
    );
    try {
      final dto = await _remote.fetchById(id).timeout(networkTimeout);
      await (dto == null ? _local.deleteById(id) : _saveAll([dto]));
    } on Exception {
      // Offline: the next refresh brings the server version.
    }
    return row.localPhotoPaths;
  }

  /// Server first, then the cache: if Firestore refuses (not the author,
  /// offline), the spot stays displayed.
  @override
  Future<Result<void>> delete(String id) async {
    // Offline, Firestore would queue the delete and the Future would only
    // complete once back online: the user would wait with no feedback.
    // Deleting is not part of the offline features, so refuse it clearly.
    if (!await _connectivity.isOnline) return const Err(NetworkFailure());
    try {
      await _remote.delete(id);
      await _local.deleteById(id);
      return const Success(null);
    } on Exception catch (e) {
      return Err(failureFrom(e));
    }
  }

  /// Returns [local], and keeps the cache fresh with [remote] while the
  /// returned stream is listened to.
  ///
  /// The Firestore subscription starts in `onListen` and stops in
  /// `onCancel`: no query runs for a screen that is not displayed.
  Stream<T> _cacheThenRefresh<T, R>({
    required Stream<T> local,
    required Stream<R> remote,
    required Future<void> Function(R data) save,
  }) {
    StreamSubscription<T>? localSub;
    StreamSubscription<void>? remoteSub;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        localSub = local.listen(
          controller.add,
          onError: controller.addError,
          onDone: () {
            // `close` does not trigger `onCancel`: stop Firestore here too.
            remoteSub?.cancel();
            controller.close();
          },
        );
        // `asyncMap` writes the snapshots one after the other. Firestore
        // errors (offline, permission) and write errors are swallowed on
        // purpose: the cache stays on screen, the offline banner informs.
        remoteSub = remote
            .asyncMap(save)
            .listen(null, onError: (Object _, StackTrace _) {});
      },
      onCancel: () async {
        await remoteSub?.cancel();
        await localSub?.cancel();
      },
    );
    return controller.stream;
  }

  /// Copies server spots into Drift. Rows waiting for sync are kept as is
  /// (see `SpotDao.upsertAll`): the user's offline change wins.
  Future<void> _saveAll(List<SpotDto> dtos) {
    final now = _clock();
    return _local.upsertAll([for (final dto in dtos) dto.toCompanion(now)]);
  }

  /// The server says the spot no longer exists: drop it from the cache,
  /// unless it is a local creation not uploaded yet.
  Future<void> _removeDeleted(String id) async {
    final row = await _local.watchById(id).first;
    if (row != null && !row.isPendingSync) await _local.deleteById(id);
  }

  /// Nearest first.
  static List<Spot> _byDistance(List<Spot> spots, GeoPosition center) {
    final distances = {
      for (final spot in spots) spot.id: haversineKm(center, spot.position),
    };
    return spots..sort((a, b) => distances[a.id]!.compareTo(distances[b.id]!));
  }

  static List<Spot> _entities(List<SpotRow> rows) => [
    for (final row in rows) row.toEntity(),
  ];
}
