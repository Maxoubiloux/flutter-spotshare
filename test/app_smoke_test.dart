import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';

import 'helpers/app_overrides.dart';
import 'helpers/mocks.dart';

void main() {
  testWidgets('SpotShareApp builds without throwing', (tester) async {
    // Firebase is not initialised in tests: the session comes from a mock.
    final app = await appOverrides();
    final auth = MockAuthRepository();
    when(auth.authStateChanges).thenAnswer((_) => Stream.value(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [...app, authRepositoryProvider.overrideWithValue(auth)],
        child: const SpotShareApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
