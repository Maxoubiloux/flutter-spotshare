import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/usecases/delete_comment.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/comment_tile.dart';

class CommentsList extends ConsumerWidget {
  const CommentsList({
    required this.spotId,
    required this.scrollController,
    super.key,
  });

  final String spotId;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserIdProvider);
    return switch (ref.watch(commentsProvider(spotId))) {
      AsyncData(:final value) => ListView.builder(
        controller: scrollController,
        itemCount: value.isEmpty ? 1 : value.length,
        itemBuilder: (context, index) {
          if (value.isEmpty) {
            return ListTile(title: Text(context.l10n.commentsEmpty));
          }
          final comment = value[index];
          return CommentTile(
            key: ValueKey(comment.id),
            comment: comment,
            onDelete: comment.authorId == userId
                ? () => _delete(context, ref, comment)
                : null,
          );
        },
      ),
      AsyncError(:final error) => ListView(
        controller: scrollController,
        children: [
          ListTile(
            title: Text(
              error is Failure
                  ? error.toMessage(context)
                  : context.l10n.errorUnknown,
            ),
          ),
        ],
      ),
      AsyncLoading() => ListView(
        controller: scrollController,
        children: const [Center(child: CircularProgressIndicator())],
      ),
    };
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Comment comment,
  ) async {
    final result = await DeleteComment(ref.read(commentRepositoryProvider))(
      spotId: spotId,
      commentId: comment.id,
    );
    if (!context.mounted) return;
    result.fold((_) {}, (failure) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.toMessage(context))));
    });
  }
}
