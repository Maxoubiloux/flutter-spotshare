import 'package:cloud_functions/cloud_functions.dart'
    show FirebaseFunctionsException;
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/data/datasources/geocoding_functions_data_source.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/location/domain/repositories/geocoding_repository.dart';

/// [GeocodingRepository] backed by our Cloud Functions.
class GeocodingRepositoryImpl implements GeocodingRepository {
  const GeocodingRepositoryImpl(this._dataSource);

  final GeocodingFunctionsDataSource _dataSource;

  @override
  Future<Result<List<AddressSuggestion>>> search(
    String query, {
    required String lang,
  }) => _guard(() async {
    final data = await _dataSource.geocode(query, lang);
    return [for (final item in data) _parseSuggestion(item)];
  });

  @override
  Future<Result<String>> reverseGeocode(
    GeoPosition position, {
    required String lang,
  }) => _guard(
    () => _dataSource.reverseGeocode(position.lat, position.lng, lang),
  );

  /// Converts one `{address, lat, lng}` map sent by the function.
  /// Callable results arrive as `Map<Object?, Object?>`, hence the casts.
  static AddressSuggestion _parseSuggestion(Object? item) {
    final map = item! as Map<Object?, Object?>;
    return AddressSuggestion(
      label: map['address']! as String,
      lat: (map['lat']! as num).toDouble(),
      lng: (map['lng']! as num).toDouble(),
    );
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on FirebaseFunctionsException catch (e) {
      return Err(_mapFunctionsException(e));
    } on Exception catch (e) {
      return Err(UnknownFailure('geocoding', e));
    } on TypeError catch (e) {
      // Unexpected response shape (function and app out of sync).
      return Err(UnknownFailure('geocoding-format', e));
    }
  }
}

/// Maps a callable error code (thrown by `HttpsError` in geo.ts) to a
/// domain [Failure].
Failure _mapFunctionsException(FirebaseFunctionsException e) =>
    switch (e.code) {
      'unauthenticated' => const AuthFailure('unauthenticated'),
      'invalid-argument' => const ValidationFailure('geocoding-input'),
      'not-found' => const NotFoundFailure(),
      'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
      _ => UnknownFailure(e.code, e),
    };
