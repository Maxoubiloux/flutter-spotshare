import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/favorites_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/my_spots_grid.dart';

/// "My spots" and "My favourites" tabs of the profile page.
class DashboardTabs extends StatelessWidget {
  const DashboardTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.dashboardMySpots),
              Tab(text: l10n.dashboardFavorites),
            ],
          ),
          const Expanded(
            child: TabBarView(children: [MySpotsGrid(), FavoritesGrid()]),
          ),
        ],
      ),
    );
  }
}
