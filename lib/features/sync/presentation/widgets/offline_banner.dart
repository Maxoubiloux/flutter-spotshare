import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/network/connectivity_providers.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/sync/domain/entities/sync_status.dart';
import 'package:spotshare/features/sync/presentation/sync_providers.dart';
import 'package:spotshare/features/sync/presentation/widgets/sync_failures_sheet.dart';

/// Strip above the tabs: offline, synchronising, waiting or failed.
///
/// The only widget that watches these states: the page next to it is not
/// rebuilt when the network changes.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Unknown yet: assume online rather than flash the banner at startup.
    final online = ref.watch(isOnlineProvider).value ?? true;
    final status = ref.watch(syncStatusProvider).value ?? const SyncIdle();
    final banner = switch (status) {
      // Refused actions need the user, even offline.
      SyncFailed() => _Strip(
        key: const ValueKey('failed'),
        icon: Icons.sync_problem,
        text: l10n.syncFailed,
        onTap: () => SyncFailuresSheet.show(context),
      ),
      _ when !online => _Strip(
        key: const ValueKey('offline'),
        icon: Icons.cloud_off,
        text: l10n.syncOffline,
      ),
      SyncRunning() => _Strip(
        key: const ValueKey('syncing'),
        icon: Icons.sync,
        text: l10n.syncInProgress,
      ),
      SyncPending(:final count) => _Strip(
        key: const ValueKey('pending'),
        icon: Icons.schedule,
        text: l10n.syncPending(count),
      ),
      SyncIdle() => const SizedBox(
        key: ValueKey('none'),
        width: double.infinity,
      ),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) =>
          SizeTransition(sizeFactor: animation, child: child),
      child: banner,
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.icon, required this.text, this.onTap, super.key});

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final color = theme.colorScheme.onSecondaryContainer;
    return Material(
      color: theme.colorScheme.secondaryContainer,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.sm,
          ),
          child: Row(
            spacing: spacing.sm,
            children: [
              Icon(icon, size: 18, color: color),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.labelLarge?.copyWith(color: color),
                ),
              ),
              if (onTap != null) Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
