import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// Stars + average + number of reviews of a spot.
///
/// Watches only `ratingAvg` and `ratingCount` of the spot (`select` on a
/// record): a new like or comment does not rebuild it.
class RatingSummary extends ConsumerWidget {
  const RatingSummary({required this.spotId, super.key});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (avg, count) = ref.watch(
      spotProvider(spotId).select(
        (spot) => (spot.value?.ratingAvg ?? 0, spot.value?.ratingCount ?? 0),
      ),
    );
    final l10n = context.l10n;
    final average = formatRating(context, avg);
    final text = count > 0
        ? '$average · ${l10n.ratingCount(count)}'
        : l10n.ratingCount(0);

    return Semantics(
      label: count > 0
          ? '${l10n.ratingAverage(average)}, ${l10n.ratingCount(count)}'
          : l10n.ratingCount(0),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RatingStars(value: avg),
          const SizedBox(width: 8),
          // The average changes a moment after rating (Cloud Function):
          // fade the new value in.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              text,
              key: ValueKey(text),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}
