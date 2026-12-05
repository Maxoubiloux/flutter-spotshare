// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';

/// Address <-> position conversions, done by our Cloud Functions (the Google
/// API key never reaches the app).
abstract interface class GeocodingRepository {
  /// Up to 5 places matching [query]. [lang] is `fr` or `en`.
  Future<Result<List<AddressSuggestion>>> search(
    String query, {
    required String lang,
  });

  /// Readable address of [position].
  Future<Result<String>> reverseGeocode(
    GeoPosition position, {
    required String lang,
  });
}
