import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/combine_streams.dart';
import 'package:spotshare/features/social/data/datasources/rating_remote_data_source.dart';
import 'package:spotshare/features/social/data/mappers/review_mapper.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/domain/repositories/rating_repository.dart';
import 'package:spotshare/features/sync/data/offline_writer.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Offline, a review waits in the outbox and is shown among the others.
///
/// Writes only the review document: `ratingAvg` / `ratingCount` on the spot
/// are computed by the `onRatingWritten` Cloud Function.
class RatingRepositoryImpl implements RatingRepository {
  const RatingRepositoryImpl(this._remote, this._writer);

  final RatingRemoteDataSource _remote;
  final OfflineWriter _writer;

  @override
  Stream<List<Review>> watchReviews(String spotId, {int limit = 20}) =>
      combineStreams(
        _remote.watchReviews(spotId, limit: limit),
        _writer.outbox.watchOps(),
        (online, ops) {
          final mine = _waiting(spotId, ops);
          return [
            ?mine,
            for (final dto in online)
              if (dto.userId != mine?.userId) reviewFromDto(dto, spotId),
          ];
        },
      ).handleError((Object error) => throw failureFrom(error));

  @override
  Stream<Review?> watchMyReview({
    required String spotId,
    required String uid,
  }) => combineStreams(
    _remote.watchReview(spotId, uid),
    _writer.outbox.watchOps(),
    (dto, ops) =>
        _waiting(spotId, ops) ??
        (dto == null ? null : reviewFromDto(dto, spotId)),
  ).handleError((Object error) => throw failureFrom(error));

  /// Last review of the user not sent yet, if any.
  static Review? _waiting(String spotId, List<PendingOp> ops) {
    final last = ops
        .where(
          (op) => op.type == PendingOpType.rateSpot && op.entityId == spotId,
        )
        .lastOrNull;
    return last == null ? null : reviewFromJson(spotId, last.payload);
  }

  @override
  Future<Result<void>> rate(Review review) => _writer.write(
    type: PendingOpType.rateSpot,
    spotId: review.spotId,
    uid: review.userId,
    payload: reviewToJson(review),
    send: () => _remote.setReview(review.spotId, reviewToDto(review)),
  );

  @override
  Future<Result<void>> deleteMyReview({
    required String spotId,
    required String uid,
  }) async {
    try {
      await _remote.deleteReview(spotId, uid);
      return const Success<void>(null);
    } catch (error) {
      return Err(failureFrom(error));
    }
  }
}
