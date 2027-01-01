import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';

/// Access to spots, whatever the source (memory, Firestore, Drift cache).
///
/// The domain only knows this interface: swapping the implementation only
/// touches `spotRepositoryProvider`.
abstract interface class SpotRepository {
  /// Latest spots, newest first. The feed increases [limit] to paginate.
  Stream<List<Spot>> watchFeed({required int limit, SpotCategory? category});

  /// The spot with [id], or `null` once it is deleted / unknown.
  Stream<Spot?> watchSpot(String id);

  /// Spots created by [authorId], newest first (profile dashboard).
  Stream<List<Spot>> watchByAuthor(String authorId);

  /// Spots within [radiusKm] of [center], nearest first.
  Future<Result<List<Spot>>> getNearby({
    required GeoPosition center,
    required double radiusKm,
  });

  /// Saved on the device at once, then sent when the network allows it.
  Future<Result<Spot>> create(SpotDraft draft);

  /// Edits the spot whose id is `draft.id`.
  Future<Result<Spot>> update(SpotDraft draft);

  Future<Result<void>> delete(String id);

  /// Undoes a creation ([neverPublished]) or an edition refused by the
  /// server. Returns the local photos that are no longer used.
  Future<List<String>> discardLocalChanges(
    String id, {
    required bool neverPublished,
  });
}
