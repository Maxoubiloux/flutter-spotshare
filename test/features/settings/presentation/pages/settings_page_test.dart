import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';
import 'package:spotshare/features/settings/presentation/pages/settings_page.dart';

import '../../../../helpers/mocks.dart';

void main() {
  /// The real root widget, opened on the settings page.
  Future<void> pumpSettings(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'settings.locale': 'fr'});
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const SettingsPage()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appRouterProvider.overrideWithValue(router),
          authStateProvider.overrideWith((ref) => Stream.value(null)),
          profileRepositoryProvider.overrideWithValue(MockProfileRepository()),
        ],
        child: const SpotShareApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('selecting English switches labels to English', (tester) async {
    await pumpSettings(tester);
    expect(find.text('Réglages'), findsOneWidget);

    await tester.tap(find.text('Anglais'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Réglages'), findsNothing);
  });

  testWidgets('selecting dark applies the dark theme', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Sombre'));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(SettingsPage));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
