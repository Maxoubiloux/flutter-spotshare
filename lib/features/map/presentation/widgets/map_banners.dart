import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/location/presentation/location_providers.dart';
import 'package:spotshare/features/map/presentation/map_providers.dart';

/// Explains why the map is not centred on the user.
class LocationDeniedBanner extends ConsumerWidget {
  const LocationDeniedBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed = ref.watch(currentPositionProvider.select((p) => p.hasError));
    if (!failed) return const SizedBox.shrink();
    return MaterialBanner(
      content: Text(context.l10n.mapLocationDenied),
      actions: [
        TextButton(
          onPressed: () =>
              ref.read(locationRepositoryProvider).openAppSettings(),
          child: Text(context.l10n.mapOpenSettings),
        ),
      ],
    );
  }
}

/// Loading bar, error or "nothing here", over the map.
class MapStatusBanner extends ConsumerWidget {
  const MapStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spots = ref.watch(visibleSpotsProvider);
    return switch (spots) {
      AsyncValue(isLoading: true) => const LinearProgressIndicator(),
      AsyncData(:final value) when value.isEmpty => Chip(
        label: Text(context.l10n.mapNoSpots),
      ),
      AsyncData() => const SizedBox.shrink(),
      _ => ActionChip(
        avatar: const Icon(Icons.refresh),
        label: Text(context.l10n.commonRetry),
        onPressed: () => ref.invalidate(nearbySpotsProvider),
      ),
    };
  }
}
