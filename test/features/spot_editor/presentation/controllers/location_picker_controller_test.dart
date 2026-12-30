import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/location/domain/repositories/geocoding_repository.dart';
import 'package:spotshare/features/location/domain/repositories/location_repository.dart';
import 'package:spotshare/features/location/presentation/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/location_picker_controller.dart';

class _MockGeocoding extends Mock implements GeocodingRepository {}

class _MockLocation extends Mock implements LocationRepository {}

void main() {
  late _MockGeocoding geocoding;
  late _MockLocation location;
  late ProviderContainer container;

  setUp(() {
    geocoding = _MockGeocoding();
    location = _MockLocation();
    container = ProviderContainer.test(
      overrides: [
        geocodingRepositoryProvider.overrideWithValue(geocoding),
        locationRepositoryProvider.overrideWithValue(location),
      ],
    );
    container.listen(locationPickerControllerProvider, (_, _) {});
  });

  test('debounces search queries', () async {
    when(() => geocoding.search('paris', lang: 'fr'))
        .thenAnswer((_) async => const Success([]));
    final controller = container.read(
      locationPickerControllerProvider.notifier,
    );

    controller
      ..search('par', lang: 'fr')
      ..search('paris', lang: 'fr');
    await Future<void>.delayed(const Duration(milliseconds: 400));

    verify(() => geocoding.search('paris', lang: 'fr')).called(1);
    verifyNever(() => geocoding.search('par', lang: 'fr'));
  });

  test('use current position fills the address', () async {
    const position = GeoPosition(48.85, 2.35);
    when(location.currentPosition)
        .thenAnswer((_) async => const Success(position));
    when(() => geocoding.reverseGeocode(position, lang: 'fr'))
        .thenAnswer((_) async => const Success('Paris'));

    final result = await container
        .read(locationPickerControllerProvider.notifier)
        .useCurrentPosition(lang: 'fr');

    expect((result as Success<AddressSuggestion>).value.label, 'Paris');
  });
}
