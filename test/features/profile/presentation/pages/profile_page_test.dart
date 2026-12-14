import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the name, bio and spots count', (tester) async {
    await tester.pumpApp(
      const ProfilePage(),
      overrides: [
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
      overrides: [myProfileProvider.overrideWithValue(const AsyncData(null))],
    );
    await tester.pumpAndSettle();

    expect(find.text('Réessayer'), findsOneWidget);
  });
}
