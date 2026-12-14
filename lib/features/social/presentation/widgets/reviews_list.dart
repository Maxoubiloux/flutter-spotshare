import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/review_tile.dart';

/// "Community reviews" section of the spot page (F21), as a sliver to be
/// placed in a `CustomScrollView`.
class ReviewsList extends ConsumerWidget {
  const ReviewsList({required this.spotId, super.key});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final content = switch (ref.watch(reviewsProvider(spotId))) {
      AsyncData(:final value) when value.isEmpty => SliverToBoxAdapter(
        child: ListTile(title: Text(l10n.ratingReviewsEmpty)),
      ),
      AsyncData(:final value) => SliverList.builder(
        itemCount: value.length,
        itemBuilder: (context, index) => ReviewTile(
          // One review per user: the user id identifies the tile.
          key: ValueKey(value[index].userId),
          review: value[index],
        ),
      ),
      AsyncError(:final error) => SliverToBoxAdapter(
        child: ListTile(
          title: Text(
            error is Failure ? error.toMessage(context) : l10n.errorUnknown,
          ),
        ),
      ),
      AsyncLoading() => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    };

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.ratingReviewsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        content,
      ],
    );
  }
}
