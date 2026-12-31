import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_actions_bar.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_info_overlay.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_media.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// One full-screen spot: media, information and actions.
class FeedCard extends StatelessWidget {
  const FeedCard({required this.spot, required this.isActive, super.key});

  final Spot spot;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final gap = context.spacing.md;
    // Above the floating button of the shell.
    const bottom = 88.0;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        // On large screens the card keeps a phone-like width.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                FeedMedia(spot: spot, isActive: isActive),
                // Keeps the white text readable on light photos.
                const IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: gap,
                  end: 80,
                  bottom: gap,
                  child: FeedInfoOverlay(spot: spot),
                ),
                PositionedDirectional(
                  end: context.spacing.sm,
                  bottom: bottom,
                  child: FeedActionsBar(spotId: spot.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
