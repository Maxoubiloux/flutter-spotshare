import 'package:freezed_annotation/freezed_annotation.dart';

part 'favorite_spot.freezed.dart';

/// A spot in the "my favourites" list of a user.
///
/// Title and thumbnail are copied from the spot when it is liked, so that
/// the list is shown with a single query (no read per spot).
@freezed
abstract class FavoriteSpot with _$FavoriteSpot {
  const factory FavoriteSpot({
    required String spotId,
    required String title,
    String? thumbUrl,
    required DateTime createdAt,
  }) = _FavoriteSpot;
}
