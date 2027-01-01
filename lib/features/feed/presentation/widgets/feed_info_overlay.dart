import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';
import 'package:spotshare/features/sync/presentation/widgets/pending_sync_badge.dart';

/// Title, category, rating and address over the photo.
class FeedInfoOverlay extends StatelessWidget {
  const FeedInfoOverlay({required this.spot, super.key});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Taps go through to the photo, which opens the spot.
    return IgnorePointer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: context.spacing.xs,
        children: [
          Text(
            spot.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.headlineSmall?.copyWith(color: Colors.white),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: context.spacing.sm,
            children: [
              CategoryChip(category: spot.category),
              PendingSyncBadge(isPending: spot.isPendingSync),
            ],
          ),
          if (spot.ratingCount > 0) RatingStars(value: spot.ratingAvg),
          Text(
            spot.address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
