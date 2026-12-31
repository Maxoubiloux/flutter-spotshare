import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';
import 'package:spotshare/features/sync/presentation/widgets/pending_sync_badge.dart';

class CommentTile extends StatelessWidget {
  const CommentTile({required this.comment, this.onDelete, super.key});

  final Comment comment;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = comment.createdAt.toLocal();
    final now = DateTime.now();
    final isToday =
        now.year == date.year && now.month == date.month && now.day == date.day;
    final dateLabel = isToday
        ? DateFormat.jm(locale).format(date)
        : DateFormat.yMMMd(locale).format(date);
    final avatar = comment.authorAvatar;
    final name = comment.authorName.trim();

    return ListTile(
      leading: CircleAvatar(
        child: avatar == null || avatar.isEmpty
            ? const Icon(Icons.person_outline)
            : ClipOval(
                child: SizedBox.square(
                  dimension: 40,
                  child: SpotImage(url: avatar, width: 40),
                ),
              ),
      ),
      title: Row(
        spacing: 8,
        children: [
          Flexible(
            child: Text(name.isEmpty ? context.l10n.commentsAnonymous : name),
          ),
          PendingSyncBadge(isPending: comment.isPendingSync),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(dateLabel), Text(comment.text)],
      ),
      onLongPress: onDelete,
      trailing: onDelete == null
          ? null
          : IconButton(
              tooltip: context.l10n.commentsDelete,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
    );
  }
}
