import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/features/social/data/datasources/rating_remote_data_source.dart';
import 'package:spotshare/features/social/data/mappers/review_mapper.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Sends a review. Idempotent by design: `ratings/{uid}` is replaced.
class RateSpotHandler implements OpHandler {
  const RateSpotHandler(this._remote);

  final RatingRemoteDataSource _remote;

  @override
  Future<void> run(PendingOp op) {
    final review = reviewFromJson(op.entityId, op.payload);
    return _remote
        .setReview(review.spotId, reviewToDto(review))
        .timeout(networkTimeout);
  }
}
