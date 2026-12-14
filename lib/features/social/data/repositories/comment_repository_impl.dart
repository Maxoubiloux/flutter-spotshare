import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/mappers/comment_mapper.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';

class CommentRepositoryImpl implements CommentRepository {
  const CommentRepositoryImpl(this._remote);

  final CommentRemoteDataSource _remote;

  @override
  Stream<List<Comment>> watchComments(String spotId, {int limit = 50}) async* {
    try {
      await for (final comments in _remote.watchComments(
        spotId,
        limit: limit,
      )) {
        yield comments.map((dto) => commentFromDto(dto, spotId)).toList();
      }
    } on FirebaseException catch (error) {
      throw _mapFailure(error);
    } catch (error) {
      throw UnknownFailure('unknown', error);
    }
  }

  @override
  Future<Result<Comment>> addComment(Comment comment) async {
    try {
      await _remote.addComment(comment.spotId, commentToDto(comment));
      return Success(comment);
    } on FirebaseException catch (error) {
      return Err(_mapFailure(error));
    } catch (error) {
      return Err(UnknownFailure('unknown', error));
    }
  }

  @override
  Future<Result<void>> deleteComment({
    required String spotId,
    required String commentId,
  }) async {
    try {
      await _remote.deleteComment(spotId, commentId);
      return const Success<void>(null);
    } on FirebaseException catch (error) {
      return Err(_mapFailure(error));
    } catch (error) {
      return Err(UnknownFailure('unknown', error));
    }
  }

  Failure _mapFailure(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return const PermissionFailure();
      case 'not-found':
        return const NotFoundFailure();
      case 'unavailable':
        return const NetworkFailure();
      default:
        return UnknownFailure(error.code, error);
    }
  }
}
