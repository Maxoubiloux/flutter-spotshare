import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/utils/debouncer.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:spotshare/features/map/presentation/controllers/map_filter_controller.dart';
import 'package:spotshare/features/map/presentation/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_list.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_preview_sheet.dart';
import 'package:spotshare/features/map/presentation/widgets/spots_map_view.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// The map (or the list) of the visible spots. Stateful for the debouncer
/// of the camera moves.
class MapContent extends ConsumerStatefulWidget {
  const MapContent({required this.asList, super.key});

  final bool asList;

  @override
  ConsumerState<MapContent> createState() => _MapContentState();
}

class _MapContentState extends ConsumerState<MapContent> {
  final _debouncer = Debouncer(const Duration(milliseconds: 400));

  @override
  void dispose() {
    _debouncer.dispose();
    super.dispose();
  }

  /// Searches the area now on screen, unless the camera barely moved.
  void _onMoved(GeoPosition target) => _debouncer.run(() {
    final current = ref.read(mapCenterProvider).value;
    if (!mounted || current == null) return;
    final radius = ref.read(mapFilterControllerProvider).radiusKm;
    if (haversineKm(current, target) > radius / 4) {
      ref.read(mapFilterControllerProvider.notifier).moveCenter(target);
    }
  });

  @override
  Widget build(BuildContext context) {
    final center = ref.watch(mapCenterProvider).value;
    if (center == null) return const AppLoader();
    // The previous markers stay while the next area loads.
    final spots = ref.watch(visibleSpotsProvider).value ?? const [];
    final radius = ref.watch(
      mapFilterControllerProvider.select((filter) => filter.radiusKm),
    );
    void open(Spot spot) => SpotPreviewSheet.show(context, spot, center);

    if (widget.asList) {
      return NearbyList(spots: spots, center: center, onSpotTap: open);
    }
    return ref.watch(mapBuilderProvider)(
      center: center,
      radiusKm: radius,
      spots: spots,
      onSpotTap: open,
      onMoved: _onMoved,
    );
  }
}
