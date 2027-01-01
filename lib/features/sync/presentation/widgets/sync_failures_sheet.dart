import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/presentation/sync_providers.dart';

/// Actions refused by the server, each to retry or to discard.
class SyncFailuresSheet extends ConsumerWidget {
  const SyncFailuresSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const SyncFailuresSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed = [
      ...?ref.watch(pendingOpsProvider).value?.where((op) => op.hasFailed),
    ];
    return SafeArea(
      child: failed.isEmpty
          ? SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: AppEmptyState(
                  message: context.l10n.syncDone,
                  icon: Icons.cloud_done_outlined,
                ),
              ),
            )
          : ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: EdgeInsets.all(context.spacing.md),
                  child: Text(
                    context.l10n.syncFailed,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                for (final op in failed)
                  _FailedOpTile(key: ValueKey(op.id), op: op),
              ],
            ),
    );
  }
}

class _FailedOpTile extends ConsumerWidget {
  const _FailedOpTile({required this.op, super.key});

  final PendingOp op;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final label = switch (op.type) {
      PendingOpType.createSpot => l10n.syncOpCreateSpot,
      PendingOpType.updateSpot => l10n.syncOpUpdateSpot,
      PendingOpType.toggleLike => l10n.syncOpLike,
      PendingOpType.addComment => l10n.syncOpComment,
      PendingOpType.rateSpot => l10n.syncOpRating,
    };
    // Title of the spot, or text of the comment.
    final detail = op.payload['title'] ?? op.payload['text'];
    return ListTile(
      title: Text(label),
      subtitle: detail is String
          ? Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis)
          : null,
      trailing: Wrap(
        children: [
          IconButton(
            tooltip: l10n.syncRetry,
            onPressed: () => ref.read(retryOpProvider)(op),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: l10n.syncDiscard,
            onPressed: () => ref.read(discardOpProvider)(op),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
