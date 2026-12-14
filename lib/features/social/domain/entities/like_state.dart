import 'package:freezed_annotation/freezed_annotation.dart';

part 'like_state.freezed.dart';

/// What a like button shows for one spot: is it liked by the current user,
/// and how many likes it has.
@freezed
abstract class LikeState with _$LikeState {
  const factory LikeState({required bool liked, required int count}) =
      _LikeState;

  // Private constructor required by freezed to add custom methods.
  const LikeState._();

  /// The state right after a tap: used for the optimistic update.
  LikeState toggled() =>
      LikeState(liked: !liked, count: count + (liked ? -1 : 1));
}
