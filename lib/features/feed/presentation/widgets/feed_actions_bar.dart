import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/social/presentation/widgets/comment_button.dart';
import 'package:spotshare/features/social/presentation/widgets/like_button.dart';
import 'package:spotshare/features/social/presentation/widgets/rate_button.dart';
import 'package:spotshare/features/social/presentation/widgets/share_button.dart';

/// Like, rate, comment and share from the feed. Each button watches its own data:
/// a like does not rebuild the card.
class FeedActionsBar extends StatelessWidget {
  const FeedActionsBar({required this.spotId, super.key});

  final String spotId;

  @override
  Widget build(BuildContext context) => IconButtonTheme(
    // White on photos, for the comment button which has no overlay style.
    data: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: Colors.white),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LikeButton(spotId: spotId, style: LikeButtonStyle.overlay),
        RateButton(spotId: spotId, style: RateButtonStyle.overlay),
        CommentButton(spotId: spotId),
        ShareButton(spotId: spotId, style: ShareButtonStyle.overlay),
      ],
    ),
  );
}
