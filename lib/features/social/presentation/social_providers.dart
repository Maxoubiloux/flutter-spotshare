import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/deeplink/deep_link_parser.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/datasources/like_remote_data_source.dart';
import 'package:spotshare/features/social/data/datasources/rating_remote_data_source.dart';
import 'package:spotshare/features/social/data/repositories/comment_repository_impl.dart';
import 'package:spotshare/features/social/data/repositories/like_repository_impl.dart';
import 'package:spotshare/features/social/data/repositories/rating_repository_impl.dart';
import 'package:spotshare/features/social/data/share_service.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/entities/favorite_spot.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';
import 'package:spotshare/features/social/domain/repositories/like_repository.dart';
import 'package:spotshare/features/social/domain/repositories/rating_repository.dart';
import 'package:spotshare/features/social/domain/repositories/share_gateway.dart';
import 'package:spotshare/features/social/domain/usecases/add_comment.dart';
import 'package:spotshare/features/social/domain/usecases/build_share_payload.dart';
import 'package:spotshare/features/social/domain/usecases/rate_spot.dart';
import 'package:spotshare/features/social/domain/usecases/share_spot.dart';
import 'package:spotshare/features/social/domain/usecases/toggle_like.dart';
import 'package:spotshare/features/sync/presentation/sync_providers.dart';

final commentRemoteDataSourceProvider = Provider<CommentRemoteDataSource>(
  (ref) => CommentRemoteDataSource(ref.watch(firestoreProvider)),
);

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => CommentRepositoryImpl(
    ref.watch(commentRemoteDataSourceProvider),
    ref.watch(offlineWriterProvider),
  ),
);

final addCommentProvider = Provider<AddComment>((ref) {
  final uuid = ref.watch(uuidProvider);
  return AddComment(
    ref.watch(commentRepositoryProvider),
    newId: () => uuid.v4(),
    clock: ref.watch(clockProvider),
  );
});

final commentsProvider = StreamProvider.autoDispose
    .family<List<Comment>, String>(
      (ref, spotId) =>
          ref.watch(commentRepositoryProvider).watchComments(spotId),
    );

// ---- Likes / favourites (F14) ----

final likeRemoteDataSourceProvider = Provider<LikeRemoteDataSource>(
  (ref) => LikeRemoteDataSource(ref.watch(firestoreProvider)),
);

final likeRepositoryProvider = Provider<LikeRepository>(
  (ref) => LikeRepositoryImpl(
    ref.watch(likeRemoteDataSourceProvider),
    ref.watch(offlineWriterProvider),
    clock: ref.watch(clockProvider),
  ),
);

final toggleLikeProvider = Provider<ToggleLike>(
  (ref) => ToggleLike(
    ref.watch(likeRepositoryProvider),
    // Read at tap time, so the use case always sees the current session.
    currentUid: () => ref.read(currentUserIdProvider),
  ),
);

/// Whether the signed-in user likes a spot. Always `false` when signed out.
final isLikedProvider = StreamProvider.autoDispose.family<bool, String>((
  ref,
  spotId,
) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(false);
  return ref
      .watch(likeRepositoryProvider)
      .watchIsLiked(spotId: spotId, uid: uid);
});

/// Favourites of the signed-in user, newest first (dashboard, F17).
final favoritesProvider = StreamProvider.autoDispose<List<FavoriteSpot>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const <FavoriteSpot>[]);
  return ref.watch(likeRepositoryProvider).watchFavorites(uid);
});

// ---- Native share sheet (F23) ----

final shareGatewayProvider = Provider<ShareGateway>(
  (ref) => const ShareService(),
);

final shareSpotProvider = Provider<ShareSpot>(
  (ref) => ShareSpot(
    ref.watch(shareGatewayProvider),
    const BuildSharePayload(host: deepLinkHost),
  ),
);

// ---- Ratings / reviews (F16) ----

final ratingRemoteDataSourceProvider = Provider<RatingRemoteDataSource>(
  (ref) => RatingRemoteDataSource(ref.watch(firestoreProvider)),
);

final ratingRepositoryProvider = Provider<RatingRepository>(
  (ref) => RatingRepositoryImpl(
    ref.watch(ratingRemoteDataSourceProvider),
    ref.watch(offlineWriterProvider),
  ),
);

final rateSpotProvider = Provider<RateSpot>(
  (ref) => RateSpot(
    ref.watch(ratingRepositoryProvider),
    // Read at submit time, so the use case always sees the current session.
    currentUser: () => ref.read(authStateProvider).value,
    clock: ref.watch(clockProvider),
  ),
);

/// Latest reviews of a spot, newest first (spot page, F21).
final reviewsProvider = StreamProvider.autoDispose.family<List<Review>, String>(
  (ref, spotId) => ref.watch(ratingRepositoryProvider).watchReviews(spotId),
);

/// Review of the signed-in user on a spot, or `null` (not rated / signed out).
final myReviewProvider = StreamProvider.autoDispose.family<Review?, String>((
  ref,
  spotId,
) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(null);
  return ref
      .watch(ratingRepositoryProvider)
      .watchMyReview(spotId: spotId, uid: uid);
});
