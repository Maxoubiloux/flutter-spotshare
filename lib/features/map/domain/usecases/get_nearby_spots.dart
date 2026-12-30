// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

/// Spots around a point, nearest first.
class GetNearbySpots {
  const GetNearbySpots(this._repository);
  final SpotRepository _repository;

  /// Larger circles would download too many documents.
  static const maxRadiusKm = 50.0;

  Future<Result<List<Spot>>> call({
    required GeoPosition center,
    required double radiusKm,
  }) async {
    if (radiusKm <= 0 || radiusKm > maxRadiusKm) {
      return const Err(ValidationFailure('radius-range', field: 'radius'));
    }
    return _repository.getNearby(center: center, radiusKm: radiusKm);
  }
}
