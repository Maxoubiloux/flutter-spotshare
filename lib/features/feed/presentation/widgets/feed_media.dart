import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_video.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/hero_tags.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';

/// Video of the spot if it has one, else its first photo. Opens the spot.
class FeedMedia extends StatelessWidget {
  const FeedMedia({required this.spot, required this.isActive, super.key});

  final Spot spot;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final video = spot.videoUrl;
    return Semantics(
      button: true,
      label: context.l10n.feedOpenDetail,
      child: GestureDetector(
        onTap: () => context.push(Routes.spot(spot.id), extra: 'feed'),
        child: video != null
            ? FeedVideo(url: video, isActive: isActive)
            : Hero(
                tag: spotHeroTag('feed', spot.id),
                child: LayoutBuilder(
                  builder: (context, constraints) => SpotImage(
                    url: spot.photoUrls.firstOrNull,
                    localPath: spot.localPhotoPaths.firstOrNull,
                    width: constraints.maxWidth,
                  ),
                ),
              ),
      ),
    );
  }
}
