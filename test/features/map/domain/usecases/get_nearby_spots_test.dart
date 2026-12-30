import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/map/domain/usecases/get_nearby_spots.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

import '../../../../helpers/mocks.dart';

const _paris = GeoPosition(48.85, 2.35);

void main() {
  late MockSpotRepository repository;
  setUp(() => repository = MockSpotRepository());

  test('rejects a radius above 50 km', () async {
    final result = await GetNearbySpots(repository)(
      center: _paris,
      radiusKm: 51,
    );

    expect(result, isA<Err<List<Spot>>>());
    verifyZeroInteractions(repository);
  });

  test('delegates to the repository', () async {
    when(() => repository.getNearby(center: _paris, radiusKm: 5))
        .thenAnswer((_) async => const Success([]));

    await GetNearbySpots(repository)(center: _paris, radiusKm: 5);

    verify(() => repository.getNearby(center: _paris, radiusKm: 5)).called(1);
  });
}
