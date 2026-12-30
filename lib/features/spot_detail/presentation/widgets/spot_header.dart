import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_summary.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';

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
            if (spot.isPendingSync)
              Chip(
                avatar: const Icon(Icons.sync),
                label: Text(context.l10n.spotPendingSync),
              ),
          ],
        ),
        SizedBox(height: spacing.sm),
        RatingSummary(spotId: spot.id),
      ],
    );
  }
}
