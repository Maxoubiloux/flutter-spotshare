import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpApp(
      const EditProfilePage(),
      overrides: [
        myProfileProvider.overrideWithValue(
          const AsyncData(
            UserProfile(uid: 'u1', displayName: 'Alice', bio: 'Café'),
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();
  }

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(const Key('profile.save')));

  testWidgets('prefills the form with the current profile', (tester) async {
    await pumpPage(tester);

    expect(find.text('Alice'), findsWidgets);
    expect(find.text('Café'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNotNull);
  });

  testWidgets('shows bio error when text exceeds 280 characters', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.enterText(find.byKey(const Key('profile.bio')), 'a' * 281);
    await tester.pump();

    expect(find.text('280 caractères maximum'), findsOneWidget);
    expect(saveButton(tester).onPressed, isNull);
  });
}
