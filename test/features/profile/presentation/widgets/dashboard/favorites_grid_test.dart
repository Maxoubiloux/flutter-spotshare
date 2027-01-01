import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/favorites_grid.dart';
import 'package:spotshare/features/profile/presentation/widgets/dashboard/spot_grid_tile.dart';
import 'package:spotshare/features/social/domain/entities/favorite_spot.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';

import '../../../../../helpers/fixtures.dart';
import '../../../../../helpers/pump_app.dart';

void main() {
  final favorite = FavoriteSpot(
    spotId: 's1',
    title: 'Café',
    createdAt: fixedNow,
  );

  testWidgets('shows favourites from provider', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: FavoritesGrid()),
      overrides: [
        favoritesProvider.overrideWithValue(AsyncData([favorite])),
      ],
    );
    await tester.pumpAndSettle();

    final tile = tester.widget<SpotGridTile>(find.byType(SpotGridTile));
    expect(tile.spotId, 's1');
    expect(tile.heroSource, 'fav');
    expect(find.text('Café'), findsOneWidget);
  });

  testWidgets('shows the empty state without favourites', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: FavoritesGrid()),
      overrides: [favoritesProvider.overrideWithValue(const AsyncData([]))],
    );
    await tester.pumpAndSettle();
    expect(find.text("Aucun favori pour l'instant"), findsOneWidget);
  });

  testWidgets('shows error view with retry', (tester) async {
    var online = false;
    await tester.pumpApp(
      const Scaffold(body: FavoritesGrid()),
      overrides: [
        favoritesProvider.overrideWith((ref) {
          return online
              ? Stream.value([favorite])
              : Stream.error(const PermissionFailure());
        }),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Action non autorisée'), findsOneWidget);

    online = true;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Café'), findsOneWidget);
  });
}
