import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/dashboard_tabs.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_header.dart';

/// "Profile" tab: header, actions, then the dashboard.
///
/// Watches nothing itself: only [ProfileHeader] rebuilds when the profile
/// changes.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  /// Keeps the header readable on a tablet; the grids use the full width.
  static const maxHeaderWidth = 600.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          IconButton(
            tooltip: l10n.profileSettings,
            onPressed: () => context.push(Routes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      // The header scrolls away with the grids: in landscape they would
      // have no height left below it.
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxHeaderWidth),
                child: const Column(
                  children: [ProfileHeader(), _ProfileActions()],
                ),
              ),
            ),
          ),
        ],
        body: const DashboardTabs(),
      ),
    );
  }
}

class _ProfileActions extends StatelessWidget {
  const _ProfileActions();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.md),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        children: [
          FilledButton.tonalIcon(
            key: const Key('profile.edit'),
            onPressed: () => context.push(Routes.profileEdit),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.profileEdit),
          ),
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.settings),
            icon: const Icon(Icons.settings_outlined),
            label: Text(l10n.profileSettings),
          ),
          const _SignOutButton(),
        ],
      ),
    );
  }
}

class _SignOutButton extends ConsumerWidget {
  const _SignOutButton();

  /// On success there is nothing to do: the router sends a signed-out
  /// user back to the login page.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(signOutProvider)();
    if (!context.mounted) return;
    if (result case Err(:final failure)) {
      context.showError(failure.toMessage(context));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextButton.icon(
      key: const Key('profile.signOut'),
      onPressed: () => _signOut(context, ref),
      icon: const Icon(Icons.logout),
      label: Text(context.l10n.authSignOut),
    );
  }
}
