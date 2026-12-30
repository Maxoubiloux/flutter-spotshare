import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/map/domain/entities/map_filter.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

/// Radius, category and searched area of the map.
class MapFilterController extends Notifier<MapFilter> {
  @override
  MapFilter build() => const MapFilter();

  void setRadius(double radiusKm) => state = state.copyWith(radiusKm: radiusKm);

  void setCategory(SpotCategory? category) =>
      state = state.copyWith(category: category);

  /// `null` goes back to the user position.
  void moveCenter(GeoPosition? center) =>
      state = state.copyWith(center: center);
}

final mapFilterControllerProvider =
    NotifierProvider.autoDispose<MapFilterController, MapFilter>(
      MapFilterController.new,
    );
