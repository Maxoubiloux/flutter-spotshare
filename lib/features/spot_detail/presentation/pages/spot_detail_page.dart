import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_detail_view.dart';

class SpotDetailPage extends ConsumerWidget {
  const SpotDetailPage({
    required this.spotId,
    this.heroSource = 'feed',
    super.key,
  });

  final String spotId;
  final String heroSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotProvider(spotId);
    final spot = ref.watch(provider);
    final currentUserId = ref.watch(currentUserIdProvider);
    final canEdit =
        currentUserId != null && spot.value?.authorId == currentUserId;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.detailTitle),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: context.l10n.detailEdit,
              onPressed: () => context.push(Routes.spotEdit(spotId)),
            ),
        ],
      ),
      body: SafeArea(
        child: switch (spot) {
          AsyncData(value: final value?) => SpotDetailView(
            spot: value,
            heroSource: heroSource,
          ),
          AsyncData() => AppEmptyState(message: context.l10n.detailNotFound),
          AsyncError(:final error) || AsyncLoading(:final error?) =>
            AppErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          AsyncLoading() => const AppLoader(),
        },
      ),
    );
  }
}
