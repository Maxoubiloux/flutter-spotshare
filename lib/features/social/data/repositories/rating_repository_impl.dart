import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/data/datasources/rating_remote_data_source.dart';
import 'package:spotshare/features/social/data/mappers/review_mapper.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/domain/repositories/rating_repository.dart';

/// Writes only the review document: `ratingAvg` / `ratingCount` on the spot
/// are computed by the `onRatingWritten` Cloud Function.
class RatingRepositoryImpl implements RatingRepository {
  const RatingRepositoryImpl(this._remote);

  final RatingRemoteDataSource _remote;

  @override
  Stream<List<Review>> watchReviews(String spotId, {int limit = 20}) async* {
    try {
      await for (final reviews in _remote.watchReviews(spotId, limit: limit)) {
        yield reviews.map((dto) => reviewFromDto(dto, spotId)).toList();
      }
    } on FirebaseException catch (error) {
      throw _mapFailure(error);
    } catch (error) {
      throw UnknownFailure('unknown', error);
    }
  }

  @override
  Stream<Review?> watchMyReview({
    required String spotId,
    required String uid,
  }) async* {
    try {
      await for (final dto in _remote.watchReview(spotId, uid)) {
        yield dto == null ? null : reviewFromDto(dto, spotId);
      }
    } on FirebaseException catch (error) {
      throw _mapFailure(error);
    } catch (error) {
      throw UnknownFailure('unknown', error);
    }
  }

  @override
  Future<Result<void>> rate(Review review) async {
    try {
      await _remote.setReview(review.spotId, reviewToDto(review));
      return const Success<void>(null);
    } on FirebaseException catch (error) {
      return Err(_mapFailure(error));
    } catch (error) {
      return Err(UnknownFailure('unknown', error));
    }
  }

  @override
  Future<Result<void>> deleteMyReview({
    required String spotId,
    required String uid,
  }) async {
    try {
      await _remote.deleteReview(spotId, uid);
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
