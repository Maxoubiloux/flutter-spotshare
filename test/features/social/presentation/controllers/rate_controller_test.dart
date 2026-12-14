import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/social/domain/usecases/rate_spot.dart';
import 'package:spotshare/features/social/presentation/controllers/rate_controller.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';

class MockRateSpot extends Mock implements RateSpot {}

void main() {
  const spotId = 'spot-1';
  late MockRateSpot rateSpot;
  late ProviderContainer container;
  late List<SubmitState> states;

  setUp(() {
    rateSpot = MockRateSpot();
    container = ProviderContainer.test(
      overrides: [rateSpotProvider.overrideWithValue(rateSpot)],
    );
    states = [];
    container.listen(
      rateControllerProvider(spotId),
      (_, next) => states.add(next),
      fireImmediately: true,
    );
  });

  RateController controller() =>
      container.read(rateControllerProvider(spotId).notifier);

  test('emits loading then success', () async {
    when(() => rateSpot(spotId: spotId, value: 4, comment: 'Top'))
        .thenAnswer((_) async => const Success<void>(null));

    await controller().submit(value: 4, comment: 'Top');

    expect(states, [
      isA<SubmitInitial>(),
      isA<SubmitLoading>(),
      isA<SubmitSuccess>(),
    ]);
    verify(() => rateSpot(spotId: spotId, value: 4, comment: 'Top')).called(1);
  });

  test('emits loading then failure', () async {
    when(() => rateSpot(spotId: spotId, value: 0))
        .thenAnswer((_) async => const Err(ValidationFailure('rating-range')));

    await controller().submit(value: 0);

    expect(states, [
      isA<SubmitInitial>(),
      isA<SubmitLoading>(),
      isA<SubmitFailure>().having(
        (state) => state.failure,
        'failure',
        isA<ValidationFailure>(),
      ),
    ]);
  });
}
