import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/pages/register_page.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  Future<void> fillForm(WidgetTester tester, {required String name}) async {
    await tester.pumpApp(
      const RegisterPage(),
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    await tester.enterText(find.byKey(const Key('auth.displayName')), name);
    await tester.enterText(
      find.byKey(const Key('auth.email')),
      'bob@spotshare.app',
    );
    await tester.enterText(find.byKey(const Key('auth.password')), '12345678');
    await tester.pump();
  }

  FilledButton submitButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(const Key('auth.submit')));

  testWidgets('disables submit while the display name is too short', (
    tester,
  ) async {
    await fillForm(tester, name: 'B');

    expect(find.text('Entre 2 et 40 caractères'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);
  });

  testWidgets('sends the three fields to the repository', (tester) async {
    when(
      () => repository.signUpWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
        displayName: any(named: 'displayName'),
      ),
    ).thenAnswer((_) async => const Success(fakeUser));
    await fillForm(tester, name: 'Bob');

    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    verify(
      () => repository.signUpWithEmail(
        email: 'bob@spotshare.app',
        password: '12345678',
        displayName: 'Bob',
      ),
    ).called(1);
  });
}
