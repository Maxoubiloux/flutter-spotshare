import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/social/presentation/widgets/comments_sheet.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

enum CommentButtonStyle { icon, labeled }

class CommentButton extends ConsumerWidget {
  const CommentButton({
    required this.spotId,
    this.style = CommentButtonStyle.icon,
    super.key,
  });

  final String spotId;
  final CommentButtonStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      spotProvider(spotId).select((spot) => spot.value?.commentsCount ?? 0),
    );
    final label = context.l10n.commentsCount(count);
    final icon = const Icon(Icons.chat_bubble_outline);
    void open() => CommentsSheet.show(context, spotId);

    if (style == CommentButtonStyle.labeled) {
      return TextButton.icon(onPressed: open, icon: icon, label: Text(label));
    }
    return IconButton(
      tooltip: label,
      onPressed: open,
      icon: Badge(
        label: Text('$count'),
        isLabelVisible: count > 0,
        child: icon,
      ),
    );
  }
}
