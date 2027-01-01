import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/hero_tags.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';

/// Short description of a marker, with a button to open the spot.
class SpotPreviewSheet extends StatelessWidget {
  const SpotPreviewSheet({required this.spot, required this.center, super.key});

  final Spot spot;
  final GeoPosition center;

  static Future<void> show(
    BuildContext context,
    Spot spot,
    GeoPosition center,
  ) async {
    // The sheet returns `true` to open the spot: the navigation then starts
    // from the map, once the sheet is closed.
    final open = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      // Above the shell: its '+' button would cover the sheet.
      useRootNavigator: true,
      builder: (_) => SpotPreviewSheet(spot: spot, center: center),
    );
    if ((open ?? false) && context.mounted) {
      await context.push(Routes.spot(spot.id), extra: 'map');
    }
  }

  @override
  Widget build(BuildContext context) {
    final distance = haversineKm(center, spot.position).toStringAsFixed(1);
    // Scrollable: the content is taller than a phone held sideways.
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(context.spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: context.spacing.sm,
          children: [
            SizedBox(
              height: 120,
              width: 200,
              child: Hero(
                tag: spotHeroTag('map', spot.id),
                child: SpotImage(
                  url: spot.thumbUrl ?? spot.photoUrls.firstOrNull,
                  localPath: spot.localPhotoPaths.firstOrNull,
                  width: 200,
                ),
              ),
            ),
            Text(spot.title, style: Theme.of(context).textTheme.titleLarge),
            RatingStars(value: spot.ratingAvg),
            Text(context.l10n.mapDistance(distance)),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.mapViewSpot),
            ),
          ],
        ),
      ),
    );
  }
}
