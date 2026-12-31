// Pure Dart: usable from the domain layer.
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

part 'map_filter.freezed.dart';

/// What the map shows.
@freezed
abstract class MapFilter with _$MapFilter {
  const factory MapFilter({
    @Default(5) double radiusKm,
    SpotCategory? category,

    /// Searched area; `null` = around the user.
    GeoPosition? center,
  }) = _MapFilter;

  static const radiusOptions = <double>[1, 5, 10, 25];
}
