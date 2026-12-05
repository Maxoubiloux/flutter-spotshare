import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/data/datasources/geocoding_functions_data_source.dart';
import 'package:spotshare/features/location/data/repositories/geocoding_repository_impl.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';

class _MockDataSource extends Mock implements GeocodingFunctionsDataSource {}

void main() {
  late _MockDataSource dataSource;
  late GeocodingRepositoryImpl repository;

  setUp(() {
    dataSource = _MockDataSource();
    repository = GeocodingRepositoryImpl(dataSource);
  });

  FirebaseFunctionsException error(String code) =>
      FirebaseFunctionsException(code: code, message: code);

  test('maps functions unauthenticated to AuthFailure', () async {
    when(() => dataSource.geocode(any(), any()))
        .thenThrow(error('unauthenticated'));

    final result = await repository.search('Paris', lang: 'fr');

    expect((result as Err).failure, isA<AuthFailure>());
  });

  test('maps deadline-exceeded to NetworkFailure', () async {
    when(() => dataSource.reverseGeocode(any(), any(), any()))
        .thenThrow(error('deadline-exceeded'));

    final result = await repository.reverseGeocode(
      const GeoPosition(48.85, 2.35),
      lang: 'fr',
    );

    expect((result as Err).failure, isA<NetworkFailure>());
  });

  test('parses suggestions', () async {
    when(() => dataSource.geocode(any(), any())).thenAnswer(
      (_) async => [
        <Object?, Object?>{
          'address': '1 Rue de Rivoli',
          'lat': 48.85,
          'lng': 2,
        },
      ],
    );

    final result = await repository.search('Rivoli', lang: 'en');

    expect((result as Success<List<AddressSuggestion>>).value, const [
      AddressSuggestion(label: '1 Rue de Rivoli', lat: 48.85, lng: 2),
    ]);
    verify(() => dataSource.geocode('Rivoli', 'en')).called(1);
  });

  test('reports a malformed response as UnknownFailure', () async {
    when(() => dataSource.geocode(any(), any())).thenAnswer(
      (_) async => [
        <Object?, Object?>{'label': 'wrong shape'},
      ],
    );

    final result = await repository.search('Rivoli', lang: 'en');

    expect((result as Err).failure, isA<UnknownFailure>());
  });

  test('returns the reverse geocoded address', () async {
    when(() => dataSource.reverseGeocode(any(), any(), any()))
        .thenAnswer((_) async => '1 Rue de Rivoli, Paris');

    final result = await repository.reverseGeocode(
      const GeoPosition(48.85, 2.35),
      lang: 'fr',
    );

    expect((result as Success<String>).value, '1 Rue de Rivoli, Paris');
  });
}
