import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/widgets/app_async_view.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/dashboard_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/spot_grid_tile.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';

/// Favourite spots of the signed-in user, last liked first.
class FavoritesGrid extends ConsumerWidget {
  const FavoritesGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppAsyncView(
    value: ref.watch(favoritesProvider),
    onRetry: () => ref.invalidate(favoritesProvider),
    data: (favorites) => favorites.isEmpty
        ? AppEmptyState(
            message: context.l10n.dashboardNoFavorites,
            icon: Icons.favorite_border,
          )
        : DashboardGrid(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final favorite = favorites[index];
              return SpotGridTile(
                key: ValueKey(favorite.spotId),
                spotId: favorite.spotId,
                title: favorite.title,
                imageUrl: favorite.thumbUrl,
                heroSource: 'fav',
              );
            },
          ),
  );
}
