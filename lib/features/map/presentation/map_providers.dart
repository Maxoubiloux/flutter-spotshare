import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/presentation/location_providers.dart';
import 'package:spotshare/features/map/domain/usecases/get_nearby_spots.dart';
import 'package:spotshare/features/map/presentation/controllers/map_filter_controller.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// Used when the position is unknown (permission refused, GPS off).
const fallbackCenter = GeoPosition(48.8566, 2.3522); // Paris

final getNearbySpotsProvider = Provider<GetNearbySpots>(
  (ref) => GetNearbySpots(ref.watch(spotRepositoryProvider)),
);

/// Centre of the search: the area chosen on the map, else the user.
final mapCenterProvider = FutureProvider.autoDispose<GeoPosition>((ref) async {
  final chosen = ref.watch(
    mapFilterControllerProvider.select((filter) => filter.center),
  );
  if (chosen != null) return chosen;
  try {
    return await ref.watch(currentPositionProvider.future);
  } on Failure {
    return fallbackCenter; // The banner explains why.
  }
});

/// Spots of the circle. Does not watch the category: changing it sends no
/// new request.
final nearbySpotsProvider = FutureProvider.autoDispose<List<Spot>>((ref) async {
  final radius = ref.watch(
    mapFilterControllerProvider.select((filter) => filter.radiusKm),
  );
  final center = await ref.watch(mapCenterProvider.future);
  return unwrap(
    await ref.watch(getNearbySpotsProvider)(center: center, radiusKm: radius),
  );
});

/// [nearbySpotsProvider] filtered by category.
final visibleSpotsProvider = Provider.autoDispose<AsyncValue<List<Spot>>>((
  ref,
) {
  final category = ref.watch(
    mapFilterControllerProvider.select((filter) => filter.category),
  );
  return ref
      .watch(nearbySpotsProvider)
      .whenData(
        (spots) => [
          for (final spot in spots)
            if (category == null || spot.category == category) spot,
        ],
      );
});
