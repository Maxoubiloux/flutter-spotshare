import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/combine_streams.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/dtos/comment_dto.dart';
import 'package:spotshare/features/social/data/mappers/comment_mapper.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';
import 'package:spotshare/features/sync/data/offline_writer.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Offline, a comment waits in the outbox and is shown among the others.
class CommentRepositoryImpl implements CommentRepository {
  const CommentRepositoryImpl(this._remote, this._writer);

  final CommentRemoteDataSource _remote;
  final OfflineWriter _writer;

  @override
  Stream<List<Comment>> watchComments(String spotId, {int limit = 50}) {
    return combineStreams(
      _remote.watchComments(spotId, limit: limit),
      _writer.outbox.watchOps(),
      (online, ops) => _merge(spotId, online, ops),
    ).handleError((Object error) => throw failureFrom(error));
  }

  /// Newest first. A comment just sent can be in both lists for a moment.
  static List<Comment> _merge(
    String spotId,
    List<CommentDto> online,
    List<PendingOp> ops,
  ) {
    final onlineIds = {for (final dto in online) dto.id};
    final waiting = [
      for (final op in _commentOps(spotId, ops))
        if (!onlineIds.contains(op.payload['id']))
          commentFromJson(spotId, op.payload),
    ];
    return [
      ...waiting.reversed,
      for (final dto in online) commentFromDto(dto, spotId),
    ];
  }

  static Iterable<PendingOp> _commentOps(String spotId, List<PendingOp> ops) =>
      ops.where(
        (op) => op.type == PendingOpType.addComment && op.entityId == spotId,
      );

  @override
  Future<Result<Comment>> addComment(Comment comment) async {
    final result = await _writer.write(
      type: PendingOpType.addComment,
      spotId: comment.spotId,
      uid: comment.authorId,
      payload: commentToJson(comment),
      send: () => _remote.addComment(comment.spotId, commentToDto(comment)),
    );
    return result.fold((_) => Success(comment), Err.new);
  }

  @override
  Future<Result<void>> deleteComment({
    required String spotId,
    required String commentId,
  }) async {
    try {
      // Still in the queue: it never reached the server.
      final ops = await _writer.outbox.watchOps().first;
      for (final op in _commentOps(spotId, ops)) {
        if (op.payload['id'] == commentId) {
          await _writer.outbox.remove(op.id);
          return const Success(null);
        }
      }
      await _remote.deleteComment(spotId, commentId).timeout(networkTimeout);
      return const Success<void>(null);
    } catch (error) {
      return Err(failureFrom(error));
    }
  }
}
