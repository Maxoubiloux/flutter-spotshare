import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/widgets/responsive_scaffold.dart';
import 'package:spotshare/features/sync/presentation/widgets/offline_banner.dart';

/// Tab shell around the feed / map / profile branches.
///
/// [navigationShell] is provided by `StatefulShellRoute.indexedStack`: it
/// keeps every branch alive in an `IndexedStack`, so each tab keeps its
/// scroll position and navigation stack when the user switches tabs.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ResponsiveScaffold(
      destinations: [
        AppDestination(
          icon: Icons.explore_outlined,
          selectedIcon: Icons.explore,
          label: l10n.navFeed,
        ),
        AppDestination(
          icon: Icons.map_outlined,
          selectedIcon: Icons.map,
          label: l10n.navMap,
        ),
        AppDestination(
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          label: l10n.navProfile,
        ),
      ],
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: _goBranch,
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.shellCreateSpot,
        onPressed: () => context.push(Routes.spotNew),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  /// Tapping the current tab again goes back to the root of that tab.
  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
