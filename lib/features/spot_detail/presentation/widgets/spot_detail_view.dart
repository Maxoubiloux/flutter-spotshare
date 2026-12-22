import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/window_size.dart';
import 'package:spotshare/features/social/presentation/widgets/reviews_list.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_actions_bar.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_description.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_gallery.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_header.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_info_section.dart';

class SpotDetailView extends StatelessWidget {
  const SpotDetailView({
    required this.spot,
    required this.heroSource,
    super.key,
  });

  final Spot spot;
  final String heroSource;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final hasPhotos =
        spot.photoUrls.isNotEmpty || spot.localPhotoPaths.isNotEmpty;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns =
            hasPhotos &&
            WindowSize.fromWidth(constraints.maxWidth) == WindowSize.expanded;
        final details = _SpotDetailsScroll(
          spot: spot,
          showGallery: hasPhotos && !twoColumns,
        );
        if (!twoColumns) return details;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: SpotGallery(spot: spot),
              ),
            ),
            Expanded(child: details),
          ],
        );
      },
    );
  }
}

class _SpotDetailsScroll extends StatelessWidget {
  const _SpotDetailsScroll({required this.spot, required this.showGallery});

  final Spot spot;
  final bool showGallery;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return CustomScrollView(
      slivers: [
        if (showGallery) SliverToBoxAdapter(child: SpotGallery(spot: spot)),
        SliverPadding(
          padding: EdgeInsets.all(spacing.lg),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              SpotHeader(spot: spot),
              SizedBox(height: spacing.sm),
              SpotActionsBar(spotId: spot.id),
              SizedBox(height: spacing.lg),
              SpotInfoSection(spot: spot),
              if (spot.description.trim().isNotEmpty) ...[
                SizedBox(height: spacing.lg),
                SpotDescription(
                  key: ValueKey(spot.id),
                  description: spot.description,
                ),
              ],
            ]),
          ),
        ),
        ReviewsList(spotId: spot.id),
      ],
    );
  }
}
