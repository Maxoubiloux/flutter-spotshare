import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/location/presentation/location_providers.dart';
import 'package:spotshare/features/map/presentation/map_providers.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/map/presentation/widgets/spots_map_view.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  final spots = fakeSpots.take(2).toList();
  final overrides = [
    mapCenterProvider.overrideWith((ref) => fallbackCenter),
    nearbySpotsProvider.overrideWith((ref) => spots),
    currentPositionProvider.overrideWith(
      (ref) => throw const PermissionFailure('location-denied'),
    ),
    mapBuilderProvider.overrideWithValue(
      ({
        required center,
        required radiusKm,
        required spots,
        required onSpotTap,
        required onMoved,
      }) => Text('markers: ${spots.length}'),
    ),
  ];

  testWidgets('shows the spots and the denied banner', (tester) async {
    await tester.pumpApp(const MapPage(), overrides: overrides);
    await tester.pumpAndSettle();

    expect(find.text('markers: 2'), findsOneWidget);
    expect(find.byType(MaterialBanner), findsOneWidget);
  });

  testWidgets('a spot of the list opens its preview', (tester) async {
    await tester.pumpApp(const MapPage(), overrides: overrides);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('map.toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(spots.first.title));
    await tester.pumpAndSettle();

    expect(find.text('Voir le spot'), findsOneWidget);
  });
}
