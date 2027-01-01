import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/social/presentation/widgets/comment_composer.dart';
import 'package:spotshare/features/social/presentation/widgets/comments_list.dart';

class CommentsSheet extends StatelessWidget {
  const CommentsSheet({required this.spotId, super.key});

  final String spotId;

  static Future<void> show(BuildContext context, String spotId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // Above the shell: its '+' button would cover the sheet.
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => CommentsSheet(spotId: spotId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 1,
          builder: (context, scrollController) => Column(
            children: [
              Text(
                context.l10n.commentsTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Expanded(
                child: CommentsList(
                  spotId: spotId,
                  scrollController: scrollController,
                ),
              ),
              CommentComposer(spotId: spotId),
            ],
          ),
        ),
      ),
    );
  }
}
