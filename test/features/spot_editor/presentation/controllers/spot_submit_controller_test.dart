import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_submit_controller.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockSpotRepository repository;
  late ProviderContainer container;
  final states = <SubmitState>[];

  setUp(() {
    states.clear();
    repository = MockSpotRepository();
    container = ProviderContainer.test(
      overrides: [spotRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(spotSubmitControllerProvider, (_, s) => states.add(s));
  });

  test('emits loading then success with the spot id', () async {
    when(() => repository.create(validDraft))
        .thenAnswer((_) async => Success(fakeSpot));

    await container
        .read(spotSubmitControllerProvider.notifier)
        .submit(validDraft);

    expect(states.first, isA<SubmitLoading>());
    expect((states.last as SubmitSuccess).id, fakeSpot.id);
  });

  test('emits a failure on validation error', () async {
    await container
        .read(spotSubmitControllerProvider.notifier)
        .submit(validDraft.copyWith(title: 'a'));

    expect((states.last as SubmitFailure).failure, isA<ValidationFailure>());
  });
}
