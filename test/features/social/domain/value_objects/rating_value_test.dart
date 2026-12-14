import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/value_objects/rating_value.dart';

void main() {
  test('accepts 1 to 5', () {
    for (var v = 1; v <= 5; v++) {
      expect(unwrap(RatingValue.create(v)).value, v);
    }
  });

  test('rejects 0 and 6', () {
    for (final v in [0, 6]) {
      expect(
        RatingValue.create(v),
        isA<Err<RatingValue>>().having(
          (err) => err.failure,
          'failure',
          isA<ValidationFailure>()
              .having((f) => f.message, 'message', 'rating-range')
              .having((f) => f.field, 'field', 'rating'),
        ),
      );
    }
  });
}
