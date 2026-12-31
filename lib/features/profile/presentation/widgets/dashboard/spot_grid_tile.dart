import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/spot/presentation/hero_tags.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';

/// Square thumbnail of a spot, opening its page with a Hero animation.
class SpotGridTile extends StatelessWidget {
  const SpotGridTile({
    required this.spotId,
    required this.title,
    required this.heroSource,
    this.imageUrl,
    this.localPath,
    this.isPendingSync = false,
    super.key,
  });

  final String spotId;
  final String title;

  /// `grid` (my spots) or `fav` (favourites): the same spot can be in both
  /// tabs, so each needs its own Hero tag.
  final String heroSource;
  final String? imageUrl;
  final String? localPath;
  final bool isPendingSync;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: spotHeroTag(heroSource, spotId),
            child: LayoutBuilder(
              builder: (context, constraints) => SpotImage(
                url: imageUrl,
                localPath: localPath,
                width: constraints.maxWidth,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _TileTitle(title: title),
          ),
          if (isPendingSync)
            PositionedDirectional(
              top: spacing.sm,
              end: spacing.sm,
              child: Tooltip(
                message: context.l10n.spotPendingSync,
                child: const CircleAvatar(
                  radius: 14,
                  child: Icon(Icons.sync, size: 16),
                ),
              ),
            ),
          // On top, so that the ripple is drawn over the photo.
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => context.push(Routes.spot(spotId), extra: heroSource),
            ),
          ),
        ],
      ),
    );
  }
}

/// White title on a dark gradient, readable on any photo.
class _TileTitle extends StatelessWidget {
  const _TileTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black87],
      ),
    ),
    child: Padding(
      padding: EdgeInsets.all(context.spacing.sm),
      child: SizedBox(
        width: double.infinity,
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: Colors.white),
        ),
      ),
    ),
  );
}
