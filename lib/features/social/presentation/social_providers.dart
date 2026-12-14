import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/datasources/like_remote_data_source.dart';
import 'package:spotshare/features/social/data/repositories/comment_repository_impl.dart';
import 'package:spotshare/features/social/data/repositories/like_repository_impl.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/entities/favorite_spot.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';
import 'package:spotshare/features/social/domain/repositories/like_repository.dart';
import 'package:spotshare/features/social/domain/usecases/add_comment.dart';
import 'package:spotshare/features/social/domain/usecases/toggle_like.dart';

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => CommentRepositoryImpl(
    CommentRemoteDataSource(ref.watch(firestoreProvider)),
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

final likeRepositoryProvider = Provider<LikeRepository>(
  (ref) => LikeRepositoryImpl(
    LikeRemoteDataSource(ref.watch(firestoreProvider)),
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
