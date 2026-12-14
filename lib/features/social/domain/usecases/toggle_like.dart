import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/repositories/like_repository.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// Likes or unlikes a spot for the signed-in user.
class ToggleLike {
  const ToggleLike(this._repository, {required this.currentUid});

  final LikeRepository _repository;

  /// Uid of the signed-in user, or `null` when signed out.
  final String? Function() currentUid;

  /// Sets the like of [spot] to [liked] (the new state wanted by the user).
  Future<Result<void>> call({required Spot spot, required bool liked}) async {
    final uid = currentUid();
    if (uid == null) {
      return const Err(AuthFailure('signed-out'));
    }
    return _repository.setLiked(spot: spot, uid: uid, liked: liked);
  }
}
