import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/combine_streams.dart';
import 'package:spotshare/features/social/data/datasources/like_remote_data_source.dart';
import 'package:spotshare/features/social/data/dtos/favorite_dto.dart';
import 'package:spotshare/features/social/data/mappers/favorite_mapper.dart';
import 'package:spotshare/features/social/domain/entities/favorite_spot.dart';
import 'package:spotshare/features/social/domain/repositories/like_repository.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/sync/data/offline_writer.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Offline, likes wait in the outbox; the reads apply them on top of the
/// server data, so that the heart stays as the user left it.
class LikeRepositoryImpl implements LikeRepository {
  const LikeRepositoryImpl(this._remote, this._writer, {required this.clock});

  final LikeRemoteDataSource _remote;
  final OfflineWriter _writer;

  /// Date of the like, injected to keep tests deterministic.
  final DateTime Function() clock;

  @override
  Stream<bool> watchIsLiked({required String spotId, required String uid}) =>
      combineStreams(
        _remote.watchIsLiked(spotId: spotId, uid: uid),
        _writer.outbox.watchOps(),
        (online, ops) {
          // The last action wins.
          final last = _likeOps(ops)
              .where((op) => op.entityId == spotId)
              .lastOrNull;
          return last == null ? online : last.payload['liked'] == true;
        },
      ).handleError((Object error) => throw failureFrom(error));

  @override
  Stream<List<FavoriteSpot>> watchFavorites(String uid) => combineStreams(
    _remote.watchFavorites(uid),
    _writer.outbox.watchOps(),
    _mergeFavorites,
  ).handleError((Object error) => throw failureFrom(error));

  /// Replays the waiting likes and unlikes on the list, newest first.
  static List<FavoriteSpot> _mergeFavorites(
    List<FavoriteDto> online,
    List<PendingOp> ops,
  ) {
    final favorites = [...online];
    for (final op in _likeOps(ops)) {
      favorites.removeWhere((favorite) => favorite.spotId == op.entityId);
      if (op.payload['liked'] == true) {
        favorites.insert(0, favoriteDtoFromJson(op.entityId, op.payload));
      }
    }
    return favorites.map(favoriteFromDto).toList();
  }

  static Iterable<PendingOp> _likeOps(List<PendingOp> ops) =>
      ops.where((op) => op.type == PendingOpType.toggleLike);

  @override
  Future<Result<void>> setLiked({
    required Spot spot,
    required String uid,
    required bool liked,
  }) {
    final favorite = favoriteDtoFromSpot(spot, clock());
    return _writer.write(
      type: PendingOpType.toggleLike,
      spotId: spot.id,
      uid: uid,
      payload: likeToJson(favorite, liked: liked),
      send: () => liked
          ? _remote.like(uid: uid, favorite: favorite)
          : _remote.unlike(spotId: spot.id, uid: uid),
    );
  }
}
