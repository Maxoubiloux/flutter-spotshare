import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/rate_spot_sheet.dart';
import 'package:spotshare/features/social/presentation/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// `overlay`: on a photo (feed), white icon with a shadow, average below.
/// `standard`: on a surface (spot page), themed icon only.
enum RateButtonStyle { overlay, standard }

// Keeps the white icon and text readable on light photos.
const _overlayShadows = [Shadow(blurRadius: 8, color: Colors.black54)];

/// Star that opens [RateSpotSheet]; filled when the user has rated the spot.
class RateButton extends ConsumerWidget {
  const RateButton({
    required this.spotId,
    this.style = RateButtonStyle.standard,
    super.key,
  });

  final String spotId;
  final RateButtonStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rated = ref.watch(
      myReviewProvider(spotId).select((review) => review.value != null),
    );
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final overlay = style == RateButtonStyle.overlay;

    final button = IconButton(
      key: Key('rate.$spotId'),
      tooltip: rated ? l10n.ratingRated : l10n.ratingTitle,
      onPressed: () => RateSpotSheet.show(context, spotId),
      icon: Icon(
        rated ? Icons.star : Icons.star_border,
        color: overlay
            ? Colors.white
            : (rated ? colors.primary : colors.onSurfaceVariant),
        shadows: overlay ? _overlayShadows : null,
      ),
    );
    if (!overlay) return button;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        button,
        _OverlayAverage(spotId: spotId),
      ],
    );
  }
}

/// Average under the star in the feed ("–" when nobody rated yet).
/// Rebuilt alone when the average changes.
class _OverlayAverage extends ConsumerWidget {
  const _OverlayAverage({required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (avg, count) = ref.watch(
      spotProvider(spotId).select(
        (spot) => (spot.value?.ratingAvg ?? 0, spot.value?.ratingCount ?? 0),
      ),
    );
    return Text(
      count > 0 ? formatRating(context, avg) : '–',
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: Colors.white, shadows: _overlayShadows),
    );
  }
}
