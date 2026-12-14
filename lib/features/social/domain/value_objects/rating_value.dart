import 'package:spotshare/core/error/result.dart';

/// A number of stars, always between [min] and [max].
///
/// An extension type wraps an `int` at zero runtime cost: at runtime it *is*
/// an `int`, but the compiler treats it as a distinct type. The constructor
/// is private, so the only way to get one is [create], which validates.
extension type const RatingValue._(int value) {
  static const min = 1;
  static const max = 5;

  static Result<RatingValue> create(int v) => v >= min && v <= max
      ? Success(RatingValue._(v))
      : const Err(ValidationFailure('rating-range', field: 'rating'));
}
