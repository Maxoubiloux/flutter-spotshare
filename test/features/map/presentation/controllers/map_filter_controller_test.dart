import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/map/presentation/controllers/map_filter_controller.dart';
import 'package:spotshare/features/map/presentation/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  test('changing the category sends no new request', () async {
    final repository = MockSpotRepository();
    when(() => repository.getNearby(center: fallbackCenter, radiusKm: 5))
        .thenAnswer((_) async => Success(fakeSpots));
    final container = ProviderContainer.test(
      overrides: [spotRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(visibleSpotsProvider, (_, _) {});
    container
        .read(mapFilterControllerProvider.notifier)
        .moveCenter(fallbackCenter);
    await container.read(nearbySpotsProvider.future);

    container
        .read(mapFilterControllerProvider.notifier)
        .setCategory(SpotCategory.cafe);
    await container.pump();

    final visible = container.read(visibleSpotsProvider).value!;
    expect(visible.every((s) => s.category == SpotCategory.cafe), isTrue);
    verify(() => repository.getNearby(center: fallbackCenter, radiusKm: 5))
        .called(1);
  });
}
