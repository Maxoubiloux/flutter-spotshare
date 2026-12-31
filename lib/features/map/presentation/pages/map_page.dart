import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/location/presentation/location_providers.dart';
import 'package:spotshare/features/map/presentation/controllers/map_filter_controller.dart';
import 'package:spotshare/features/map/presentation/widgets/map_banners.dart';
import 'package:spotshare/features/map/presentation/widgets/map_content.dart';
import 'package:spotshare/features/map/presentation/widgets/map_filter_bar.dart';

/// Spots around the user, on a map or in a list.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  /// Purely visual choice, local to this page.
  bool _asList = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.mapTitle),
        actions: [
          IconButton(
            key: const Key('map.toggle'),
            tooltip: _asList
                ? context.l10n.mapShowMap
                : context.l10n.mapShowList,
            icon: Icon(_asList ? Icons.map_outlined : Icons.list),
            onPressed: () => setState(() => _asList = !_asList),
          ),
          const _MyLocationButton(),
        ],
      ),
      body: Column(
        children: [
          const MapFilterBar(),
          const LocationDeniedBanner(),
          Expanded(
            child: Stack(
              children: [
                MapContent(asList: _asList),
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.all(context.spacing.sm),
                    child: const MapStatusBanner(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reads the GPS again and searches around the user.
class _MyLocationButton extends ConsumerWidget {
  const _MyLocationButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: context.l10n.mapMyLocation,
    icon: const Icon(Icons.my_location),
    onPressed: () {
      ref.invalidate(currentPositionProvider);
      ref.read(mapFilterControllerProvider.notifier).moveCenter(null);
    },
  );
}
