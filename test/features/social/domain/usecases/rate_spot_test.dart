import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/domain/repositories/rating_repository.dart';
import 'package:spotshare/features/social/domain/usecases/rate_spot.dart';

class MockRatingRepository extends Mock implements RatingRepository {}

void main() {
  const user = AppUser(
    uid: 'user-1',
    email: 'user@example.com',
    displayName: 'Camille',
    photoUrl: 'https://example.com/avatar.png',
  );
  final date = DateTime.utc(2026, 12, 14);
  late MockRatingRepository repository;
  AppUser? signedIn;
  late RateSpot rateSpot;

  setUpAll(() {
    registerFallbackValue(
      Review(spotId: '', userId: '', userName: '', value: 1, createdAt: date),
    );
  });

  setUp(() {
    repository = MockRatingRepository();
    signedIn = user;
    rateSpot = RateSpot(
      repository,
      currentUser: () => signedIn,
      clock: () => date,
    );
  });

  test('returns ValidationFailure for 6 without calling repository', () async {
    final result = await rateSpot(spotId: 'spot-1', value: 6);

    expect(
      result.fold((_) => null, (failure) => failure),
      isA<ValidationFailure>(),
    );
    verifyZeroInteractions(repository);
  });

  test('rejects a review longer than 500 characters', () async {
    final result = await rateSpot(
      spotId: 'spot-1',
      value: 4,
      comment: 'a' * 501,
    );

    expect(
      result.fold((_) => null, (failure) => failure),
      isA<ValidationFailure>(),
    );
    verifyZeroInteractions(repository);
  });

  test('returns AuthFailure when signed out', () async {
    signedIn = null;

    final result = await rateSpot(spotId: 'spot-1', value: 4);

    expect(result.fold((_) => null, (failure) => failure), isA<AuthFailure>());
    verifyZeroInteractions(repository);
  });

  test('builds review for current user', () async {
    final expected = Review(
      spotId: 'spot-1',
      userId: user.uid,
      userName: 'Camille',
      userAvatar: user.photoUrl,
      value: 4,
      comment: 'Très calme',
      createdAt: date,
    );
    when(() => repository.rate(expected))
        .thenAnswer((_) async => const Success<void>(null));

    final result = await rateSpot(
      spotId: 'spot-1',
      value: 4,
      comment: '  Très calme ',
    );

    expect(result, isA<Success<void>>());
    verify(() => repository.rate(expected)).called(1);
  });

  test('stores a blank review as no text', () async {
    when(() => repository.rate(any()))
        .thenAnswer((_) async => const Success<void>(null));

    await rateSpot(spotId: 'spot-1', value: 5, comment: '   ');

    final review =
        verify(() => repository.rate(captureAny())).captured.single as Review;
    expect(review.comment, isNull);
  });
}
