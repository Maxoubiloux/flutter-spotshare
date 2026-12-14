import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/like_state.dart';
import 'package:spotshare/features/social/domain/usecases/toggle_like.dart';
import 'package:spotshare/features/social/presentation/controllers/spot_like_controller.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

import '../../../../helpers/fixtures.dart';

class MockToggleLike extends Mock implements ToggleLike {}

void main() {
  final spot = fakeSpot.copyWith(likesCount: 3);
  late MockToggleLike toggleLike;
  late StreamController<Spot?> spotStream;

  setUp(() {
    toggleLike = MockToggleLike();
    spotStream = StreamController<Spot?>.broadcast();
    addTearDown(spotStream.close);
  });

  /// Container with a loaded spot that the user does not like yet, and
  /// the list of the controller states.
  Future<(ProviderContainer, List<LikeState>)> setUpController() async {
    final container = ProviderContainer.test(
      overrides: [
        isLikedProvider(spot.id).overrideWith((ref) => Stream.value(false)),
        spotProvider(spot.id).overrideWith((ref) => spotStream.stream),
        toggleLikeProvider.overrideWithValue(toggleLike),
      ],
    );
    final states = <LikeState>[];
    container.listen(
      spotLikeControllerProvider(spot.id),
      (_, next) => states.add(next),
    );
    final loaded = container.read(spotProvider(spot.id).future);
    spotStream.add(spot);
    await loaded;
    await container.read(isLikedProvider(spot.id).future);
    await Future<void>.delayed(Duration.zero);
    return (container, states);
  }

  test('toggle is optimistic and rolls back on failure', () async {
    final (container, states) = await setUpController();
    final pending = Completer<Result<void>>();
    when(() => toggleLike(spot: spot, liked: true))
        .thenAnswer((_) => pending.future);

    final failure = container
        .read(spotLikeControllerProvider(spot.id).notifier)
        .toggle();
    // The heart changes before the request ends.
    expect(
      container.read(spotLikeControllerProvider(spot.id)),
      const LikeState(liked: true, count: 4),
    );
    pending.complete(const Err(NetworkFailure()));

    expect(await failure, isA<NetworkFailure>());
    expect(states.map((state) => state.liked), [false, true, false]);
    expect(states.last.count, 3);
  });

  test('toggle keeps new state on success', () async {
    final (container, states) = await setUpController();
    when(() => toggleLike(spot: spot, liked: true))
        .thenAnswer((_) async => const Success<void>(null));

    final failure = await container
        .read(spotLikeControllerProvider(spot.id).notifier)
        .toggle();

    expect(failure, isNull);
    expect(states.last, const LikeState(liked: true, count: 4));

    // The Function then updates the counter: no flicker, same state.
    spotStream.add(spot.copyWith(likesCount: 4));
    await Future<void>.delayed(Duration.zero);
    expect(states.last, const LikeState(liked: true, count: 4));
    expect(states.map((state) => state.liked), [false, true]);
  });
}
