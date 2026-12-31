import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/social/presentation/widgets/comment_button.dart';
import 'package:spotshare/features/social/presentation/widgets/like_button.dart';
import 'package:spotshare/features/social/presentation/widgets/rate_button.dart';
import 'package:spotshare/features/social/presentation/widgets/share_button.dart';

class SpotActionsBar extends StatelessWidget {
  const SpotActionsBar({required this.spotId, super.key});

  final String spotId;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: context.spacing.sm,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      LikeButton(spotId: spotId),
      RateButton(spotId: spotId),
      CommentButton(spotId: spotId, style: CommentButtonStyle.labeled),
      ShareButton(spotId: spotId),
    ],
  );
}
