// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/location/domain/repositories/geocoding_repository.dart';

/// Address search for the spot editor.
///
/// Called while the user types: a query too short (or too long) to be
/// useful returns no suggestion without any network call, which also
/// limits the paid Geocoding requests.
class SearchAddress {
  const SearchAddress(this._repository);
  final GeocodingRepository _repository;

  /// Same bounds as the `geocode` Cloud Function.
  static const minLength = 3;
  static const maxLength = 200;

  Future<Result<List<AddressSuggestion>>> call(
    String query, {
    required String lang,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < minLength || trimmed.length > maxLength) {
      return const Success([]);
    }
    return _repository.search(trimmed, lang: lang);
  }
}
