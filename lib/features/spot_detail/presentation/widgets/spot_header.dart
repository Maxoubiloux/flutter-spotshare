import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_summary.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';
import 'package:spotshare/features/sync/presentation/widgets/pending_sync_badge.dart';

class SpotHeader extends StatelessWidget {
  const SpotHeader({required this.spot, super.key});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(spot.title, style: Theme.of(context).textTheme.headlineSmall),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          children: [
            CategoryChip(category: spot.category),
            PendingSyncBadge(isPending: spot.isPendingSync),
          ],
        ),
        SizedBox(height: spacing.sm),
        RatingSummary(spotId: spot.id),
      ],
    );
  }
}
