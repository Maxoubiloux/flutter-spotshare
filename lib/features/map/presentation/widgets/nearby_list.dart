import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';

/// The same spots as a list, nearest first (also easier with a screen
/// reader than a map).
class NearbyList extends StatelessWidget {
  const NearbyList({
    required this.spots,
    required this.center,
    required this.onSpotTap,
    super.key,
  });

  final List<Spot> spots;
  final GeoPosition center;
  final void Function(Spot spot) onSpotTap;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: spots.length,
    itemBuilder: (context, index) {
      final spot = spots[index];
      final km = haversineKm(center, spot.position).toStringAsFixed(1);
      return ListTile(
        leading: Icon(spot.category.icon),
        title: Text(spot.title),
        subtitle: Text(context.l10n.mapDistance(km)),
        onTap: () => onSpotTap(spot),
      );
    },
  );
}
