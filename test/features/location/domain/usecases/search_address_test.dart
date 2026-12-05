import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/location/domain/repositories/geocoding_repository.dart';
import 'package:spotshare/features/location/domain/usecases/search_address.dart';

class _MockGeocodingRepository extends Mock implements GeocodingRepository {}

void main() {
  late _MockGeocodingRepository repository;
  late SearchAddress search;

  setUp(() {
    repository = _MockGeocodingRepository();
    search = SearchAddress(repository);
  });

  test('returns empty list for queries shorter than 3 characters without calling repository', () async {
    final result = await search('  ab  ', lang: 'fr');

    expect((result as Success<List<AddressSuggestion>>).value, isEmpty);
    verifyZeroInteractions(repository);
  });

  test('returns empty list for queries longer than 200 characters', () async {
    final result = await search('a' * 201, lang: 'fr');

    expect((result as Success<List<AddressSuggestion>>).value, isEmpty);
    verifyZeroInteractions(repository);
  });

  test('delegates the trimmed query to repository', () async {
    const suggestion = AddressSuggestion(label: 'Paris', lat: 48.8, lng: 2.3);
    when(() => repository.search(any(), lang: any(named: 'lang')))
        .thenAnswer((_) async => const Success([suggestion]));

    final result = await search(' Paris ', lang: 'en');

    expect((result as Success<List<AddressSuggestion>>).value, [suggestion]);
    verify(() => repository.search('Paris', lang: 'en')).called(1);
  });
}
