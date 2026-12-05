// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/domain/repositories/geocoding_repository.dart';

/// Readable address of a position (e.g. after "use my position").
class ReverseGeocode {
  const ReverseGeocode(this._repository);
  final GeocodingRepository _repository;

  Future<Result<String>> call(GeoPosition position, {required String lang}) =>
      _repository.reverseGeocode(position, lang: lang);
}
