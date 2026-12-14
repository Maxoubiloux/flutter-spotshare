import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/repositories/like_repository.dart';
import 'package:spotshare/features/social/domain/usecases/toggle_like.dart';

import '../../../../helpers/fixtures.dart';

class MockLikeRepository extends Mock implements LikeRepository {}

void main() {
  late MockLikeRepository repository;

  setUp(() {
    repository = MockLikeRepository();
  });

  test('returns AuthFailure when no user is signed in', () async {
    final toggleLike = ToggleLike(repository, currentUid: () => null);

    final result = await toggleLike(spot: fakeSpot, liked: true);

    expect(
      result.fold((_) => null, (failure) => failure),
      isA<AuthFailure>(),
    );
    verifyZeroInteractions(repository);
  });

  test('delegates to repository with the requested state', () async {
    final toggleLike = ToggleLike(repository, currentUid: () => 'u1');
    when(
      () => repository.setLiked(spot: fakeSpot, uid: 'u1', liked: false),
    ).thenAnswer((_) async => const Success<void>(null));

    final result = await toggleLike(spot: fakeSpot, liked: false);

    expect(result, isA<Success<void>>());
    verify(
      () => repository.setLiked(spot: fakeSpot, uid: 'u1', liked: false),
    ).called(1);
  });
}
