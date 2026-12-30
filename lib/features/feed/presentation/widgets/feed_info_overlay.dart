import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';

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
          CategoryChip(category: spot.category),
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
