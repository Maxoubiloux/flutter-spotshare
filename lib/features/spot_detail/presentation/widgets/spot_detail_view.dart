import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/back_or_feed_button.dart';
import 'package:spotshare/core/widgets/window_size.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/reviews_list.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_actions_bar.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_description.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_gallery.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_header.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_info_section.dart';

class SpotDetailView extends ConsumerWidget {
  const SpotDetailView({
    required this.spot,
    required this.heroSource,
    super.key,
  });

  final Spot spot;
  final String heroSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final photoCount = spot.photoUrls.isEmpty
        ? spot.localPhotoPaths.length
        : spot.photoUrls.length;
    final userId = ref.watch(currentUserIdProvider);
    final actions = [
      // Hidden while a write is waiting: one at a time for a given spot.
      if (userId != null && userId == spot.authorId && !spot.isPendingSync)
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: context.l10n.detailEdit,
          onPressed: () => context.push(Routes.spotEdit(spot.id)),
        ),
    ];
    final gallery = photoCount > 0
        ? SpotGallery(spot: spot, heroSource: heroSource)
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns =
            gallery != null &&
            WindowSize.fromWidth(constraints.maxWidth) == WindowSize.expanded;
        if (twoColumns) {
          return Scaffold(
            appBar: AppBar(
              leading: const BackOrFeedButton(),
              title: Text(context.l10n.detailTitle),
              actions: actions,
            ),
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(spacing.lg),
                      child: gallery,
                    ),
                  ),
                  Expanded(child: _SpotDetailsScroll(spot: spot)),
                ],
              ),
            ),
          );
        }
        final galleryHeight =
            constraints.maxWidth * 9 / 16 +
            (photoCount > 1 ? kMinInteractiveDimension : 0);
        return Scaffold(
          body: SafeArea(
            top: false,
            child: _SpotDetailsScroll(
              spot: spot,
              appBar: SliverAppBar(
                leading: const BackOrFeedButton(),
                title: Text(context.l10n.detailTitle),
                actions: actions,
                pinned: true,
                expandedHeight: gallery == null
                    ? null
                    : kToolbarHeight + galleryHeight,
                flexibleSpace: gallery == null
                    ? null
                    : FlexibleSpaceBar(
                        collapseMode: CollapseMode.pin,
                        background: Padding(
                          padding: EdgeInsets.only(
                            top:
                                kToolbarHeight +
                                MediaQuery.paddingOf(context).top,
                          ),
                          child: gallery,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SpotDetailsScroll extends StatelessWidget {
  const _SpotDetailsScroll({required this.spot, this.appBar});

  final Spot spot;
  final SliverAppBar? appBar;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return CustomScrollView(
      slivers: [
        ?appBar,
        SliverPadding(
          padding: EdgeInsets.all(spacing.lg),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              SpotHeader(spot: spot),
              SizedBox(height: spacing.sm),
              SpotActionsBar(spotId: spot.id),
              SizedBox(height: spacing.lg),
              SpotInfoSection(spot: spot),
              if (spot.description.trim().isNotEmpty) ...[
                SizedBox(height: spacing.lg),
                SpotDescription(
                  key: ValueKey(spot.id),
                  description: spot.description,
                ),
              ],
            ]),
          ),
        ),
        ReviewsList(spotId: spot.id),
      ],
    );
  }
}
