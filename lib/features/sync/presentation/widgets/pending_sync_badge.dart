import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';

/// Small round badge on content that is not on the server yet.
class PendingSyncBadge extends StatelessWidget {
  const PendingSyncBadge({required this.isPending, super.key});

  final bool isPending;

  @override
  Widget build(BuildContext context) => isPending
      ? Tooltip(
          message: context.l10n.spotPendingSync,
          child: const CircleAvatar(
            radius: 14,
            child: Icon(Icons.sync, size: 16),
          ),
        )
      : const SizedBox.shrink();
}
