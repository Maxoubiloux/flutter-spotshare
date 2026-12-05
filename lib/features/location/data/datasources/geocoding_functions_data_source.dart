import 'package:cloud_functions/cloud_functions.dart';

/// Calls the `geocode` / `reverseGeocode` Cloud Functions
/// (`functions/src/geo.ts`), which hold the Google Maps key.
///
/// Returns the raw callable data; `FirebaseFunctionsException` goes through
/// and is converted by the repository.
class GeocodingFunctionsDataSource {
  const GeocodingFunctionsDataSource(this._functions);

  final FirebaseFunctions _functions;

  /// A list of `{address, lat, lng}` maps.
  Future<List<Object?>> geocode(String address, String lang) async {
    final result = await _functions
        .httpsCallable('geocode')
        .call<List<Object?>>({'address': address, 'lang': lang});
    return result.data;
  }

  /// The formatted address of the position.
  Future<String> reverseGeocode(double lat, double lng, String lang) async {
    final result = await _functions
        .httpsCallable('reverseGeocode')
        .call<String>({'lat': lat, 'lng': lng, 'lang': lang});
    return result.data;
  }
}
