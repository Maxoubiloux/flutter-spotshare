// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/domain/repositories/location_repository.dart';

/// Current GPS position of the device.
class GetCurrentPosition {
  const GetCurrentPosition(this._repository);
  final LocationRepository _repository;

  Future<Result<GeoPosition>> call() => _repository.currentPosition();
}
