import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  // Empty dashboard: these tests are about the header.
  final dashboard = [
    currentUserIdProvider.overrideWithValue('u1'),
    spotsByAuthorProvider('u1').overrideWithValue(const AsyncData([])),
    favoritesProvider.overrideWithValue(const AsyncData([])),
  ];

  testWidgets('shows the name, bio and spots count', (tester) async {
    await tester.pumpApp(
      const ProfilePage(),
      overrides: [
        ...dashboard,
        myProfileProvider.overrideWithValue(
          const AsyncData(
            UserProfile(
              uid: 'u1',
              displayName: 'Alice',
              bio: 'Street art',
              spotsCount: 3,
            ),
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Street art'), findsOneWidget);
    expect(find.text('3 spots'), findsOneWidget);
    // No avatar URL: the initial is shown instead.
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('offers to retry when the profile document is missing', (
    tester,
  ) async {
    await tester.pumpApp(
      const ProfilePage(),
      overrides: [
        ...dashboard,
        myProfileProvider.overrideWithValue(const AsyncData(null)),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('shows both dashboard tabs without overflow in landscape', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 360);
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      const ProfilePage(),
      overrides: [
        ...dashboard,
        myProfileProvider.overrideWithValue(
          const AsyncData(UserProfile(uid: 'u1', displayName: 'Alice')),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.text('Alice'), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes favoris'));
    await tester.pumpAndSettle();

    expect(find.text("Aucun favori pour l'instant"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
