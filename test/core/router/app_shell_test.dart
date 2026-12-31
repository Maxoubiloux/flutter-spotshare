import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/pages/login_page.dart';
import 'package:spotshare/features/feed/presentation/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_page.dart';
import 'package:spotshare/features/location/presentation/location_providers.dart';
import 'package:spotshare/features/map/presentation/map_providers.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/map/presentation/widgets/spots_map_view.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';

void main() {
  const user = AppUser(uid: 'u1', email: 'u1@test.dev');

  /// Pumps the real app (router included) on a phone-sized screen, with the
  /// session driven by [auth].
  Future<void> pumpApp(WidgetTester tester, Stream<AppUser?> auth) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authStateProvider.overrideWith((ref) => auth),
          // No Firebase in tests: an empty feed.
          feedProvider.overrideWith((ref) => Stream.value(const [])),
          // Nor GPS or native map.
          mapCenterProvider.overrideWith((ref) => fallbackCenter),
          nearbySpotsProvider.overrideWith((ref) => const []),
          currentPositionProvider.overrideWith((ref) => fallbackCenter),
          mapBuilderProvider.overrideWithValue(
            ({
              required center,
              required radiusKm,
              required spots,
              required onSpotTap,
              required onMoved,
            }) => const SizedBox(),
          ),
        ],
        child: const SpotShareApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tapping map destination shows the map branch', (tester) async {
    await pumpApp(tester, Stream.value(user));
    expect(find.byType(FeedPage), findsOneWidget);

    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
    // The feed branch stays alive in the IndexedStack, but offstage.
    expect(find.byType(FeedPage), findsNothing);
    expect(find.byType(FeedPage, skipOffstage: false), findsOneWidget);
  });

  testWidgets('FAB opens the spot creation route', (tester) async {
    await pumpApp(tester, Stream.value(user));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Not captured by `/spot/:id`: the editor opens, in creation mode.
    expect(find.byType(SpotEditorPage), findsOneWidget);
  });

  testWidgets('signing out redirects to login', (tester) async {
    final auth = StreamController<AppUser?>();
    addTearDown(auth.close);
    auth.add(user);
    await pumpApp(tester, auth.stream);
    expect(find.byType(FeedPage), findsOneWidget);

    auth.add(null);
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });
}
