import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/features/social/data/datasources/like_remote_data_source.dart';
import 'package:spotshare/features/social/data/mappers/favorite_mapper.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Sends a like or an unlike.
class ToggleLikeHandler implements OpHandler {
  const ToggleLikeHandler(this._remote);

  final LikeRemoteDataSource _remote;

  @override
  Future<void> run(PendingOp op) async {
    final spotId = op.entityId;
    if (op.payload['liked'] != true) {
      // Deleting a missing document is not an error.
      return _remote
          .unlike(spotId: spotId, uid: op.uid)
          .timeout(networkTimeout);
    }
    await writeOnce(
      exists: () => _remote.isLiked(spotId: spotId, uid: op.uid),
      write: () => _remote.like(
        uid: op.uid,
        favorite: favoriteDtoFromJson(spotId, op.payload),
      ),
    );
  }
}
