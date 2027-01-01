import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/widgets/app_async_view.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/dashboard_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/spot_grid_tile.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// Spots created by the signed-in user, newest first.
class MySpotsGrid extends ConsumerWidget {
  const MySpotsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUserIdProvider);
    // Signing out: the router is about to leave this page.
    if (uid == null) return const SizedBox.shrink();
    final provider = spotsByAuthorProvider(uid);
    return AppAsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (spots) => spots.isEmpty
          ? const _NoSpots()
          : DashboardGrid(
              itemCount: spots.length,
              itemBuilder: (context, index) {
                final spot = spots[index];
                return SpotGridTile(
                  key: ValueKey(spot.id),
                  spotId: spot.id,
                  title: spot.title,
                  imageUrl: spot.thumbUrl ?? spot.photoUrls.firstOrNull,
                  // The local file is only used until a photo is online.
                  localPath: spot.photoUrls.isEmpty
                      ? spot.localPhotoPaths.firstOrNull
                      : null,
                  heroSource: 'grid',
                  isPendingSync: spot.isPendingSync,
                );
              },
            ),
    );
  }
}

class _NoSpots extends StatelessWidget {
  const _NoSpots();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            AppEmptyState(message: l10n.dashboardNoSpots),
            FilledButton.tonal(
              onPressed: () => context.push(Routes.spotNew),
              child: Text(l10n.dashboardCreateFirst),
            ),
          ],
        ),
      ),
    );
  }
}
