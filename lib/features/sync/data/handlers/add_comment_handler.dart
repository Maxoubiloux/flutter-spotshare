import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/mappers/comment_mapper.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Sends a comment, under the id generated on the device.
class AddCommentHandler implements OpHandler {
  const AddCommentHandler(this._remote);

  final CommentRemoteDataSource _remote;

  @override
  Future<void> run(PendingOp op) {
    final comment = commentFromJson(op.entityId, op.payload);
    return writeOnce(
      exists: () => _remote.exists(comment.spotId, comment.id),
      write: () => _remote.addComment(comment.spotId, commentToDto(comment)),
    );
  }
}
