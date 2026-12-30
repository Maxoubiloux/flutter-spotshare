import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// What any map widget needs.
typedef MapBuilder = Widget Function({
  required GeoPosition center,
  required double radiusKm,
  required List<Spot> spots,
  required void Function(Spot spot) onSpotTap,
  required void Function(GeoPosition center) onMoved,
});

/// Google Maps by default; widget tests replace it with a fake, since a
/// native view cannot run there.
final mapBuilderProvider = Provider<MapBuilder>(
  (ref) =>
      ({
        required center,
        required radiusKm,
        required spots,
        required onSpotTap,
        required onMoved,
      }) => SpotsMapView(
        center: center,
        radiusKm: radiusKm,
        spots: spots,
        onSpotTap: onSpotTap,
        onMoved: onMoved,
      ),
);

/// The Google map: clustered markers and the search circle.
///
/// Stateful to keep the map controller and the camera position.
class SpotsMapView extends StatefulWidget {
  const SpotsMapView({
    required this.center,
    required this.radiusKm,
    required this.spots,
    required this.onSpotTap,
    required this.onMoved,
    super.key,
  });

  final GeoPosition center;
  final double radiusKm;
  final List<Spot> spots;
  final void Function(Spot spot) onSpotTap;

  /// Called when the camera stops, with what is now at its centre.
  final void Function(GeoPosition center) onMoved;

  @override
  State<SpotsMapView> createState() => _SpotsMapViewState();
}

class _SpotsMapViewState extends State<SpotsMapView> {
  static const _clusterId = ClusterManagerId('spots');
  GoogleMapController? _map;
  late LatLng _camera = _latLng(widget.center);

  static LatLng _latLng(GeoPosition p) => LatLng(p.lat, p.lng);

  @override
  void didUpdateWidget(SpotsMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // `initialCameraPosition` is read once: later moves go through the
    // controller.
    if (oldWidget.center != widget.center) {
      unawaited(
        _map?.animateCamera(CameraUpdate.newLatLng(_latLng(widget.center))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _latLng(widget.center),
        zoom: 12,
      ),
      style: dark ? _darkStyle : null,
      myLocationButtonEnabled: false,
      onMapCreated: (controller) => _map = controller,
      onCameraMove: (position) => _camera = position.target,
      onCameraIdle: () =>
          widget.onMoved(GeoPosition(_camera.latitude, _camera.longitude)),
      // Native clustering: close markers are grouped when zooming out.
      clusterManagers: {const ClusterManager(clusterManagerId: _clusterId)},
      markers: {
        for (final spot in widget.spots)
          Marker(
            markerId: MarkerId(spot.id),
            clusterManagerId: _clusterId,
            position: _latLng(spot.position),
            onTap: () => widget.onSpotTap(spot),
          ),
      },
      circles: {
        Circle(
          circleId: const CircleId('radius'),
          center: _latLng(widget.center),
          radius: widget.radiusKm * 1000,
          strokeWidth: 1,
          strokeColor: colors.primary,
          fillColor: colors.primary.withValues(alpha: 0.08),
        ),
      },
    );
  }
}

const _darkStyle =
    '[{"elementType":"geometry","stylers":[{"color":"#242f3e"}]},'
    '{"elementType":"labels.text.fill","stylers":[{"color":"#9ca5b3"}]},'
    '{"elementType":"labels.text.stroke","stylers":[{"color":"#242f3e"}]},'
    '{"featureType":"road","elementType":"geometry",'
    '"stylers":[{"color":"#38414e"}]},'
    '{"featureType":"water","elementType":"geometry",'
    '"stylers":[{"color":"#17263c"}]}]';
