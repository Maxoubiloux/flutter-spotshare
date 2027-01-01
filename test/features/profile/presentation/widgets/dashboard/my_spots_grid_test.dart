import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/my_spots_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/spot_grid_tile.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  // No photo: nothing to download in tests.
  final spots = [
    for (final spot in fakeSpots.take(3))
      spot.copyWith(photoUrls: [], thumbUrl: null),
  ];

  Future<void> pumpGrid(
    WidgetTester tester,
    List<Spot> spots, {
    Size size = const Size(400, 800),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      const Scaffold(body: MySpotsGrid()),
      overrides: [
        currentUserIdProvider.overrideWithValue('u1'),
        spotsByAuthorProvider('u1').overrideWithValue(AsyncData(spots)),
      ],
    );
    await tester.pumpAndSettle();
  }

  int columns(WidgetTester tester) {
    final grid = tester.widget<GridView>(find.byType(GridView));
    return (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
        .crossAxisCount;
  }

  testWidgets('shows empty state with create button when user has no spots', (
    tester,
  ) async {
    await pumpGrid(tester, []);
    expect(find.text("Vous n'avez encore partagé aucun spot"), findsOneWidget);
    expect(find.text('Partager mon premier spot'), findsOneWidget);
  });

  testWidgets('shows one tile per spot', (tester) async {
    await pumpGrid(tester, spots);
    expect(find.byType(SpotGridTile), findsNWidgets(3));
    expect(find.text(spots.first.title), findsOneWidget);
    expect(find.byIcon(Icons.sync), findsNothing);
  });

  testWidgets('shows a badge on a spot waiting for sync', (tester) async {
    await pumpGrid(tester, [spots.first.copyWith(isPendingSync: true)]);
    expect(find.byIcon(Icons.sync), findsOneWidget);
  });

  testWidgets('uses more columns on tablet width', (tester) async {
    await pumpGrid(tester, spots);
    expect(columns(tester), 2);
    await pumpGrid(tester, spots, size: const Size(1024, 768));
    expect(columns(tester), 5);
  });
}
