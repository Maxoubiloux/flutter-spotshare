import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/pages/login_page.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  Future<void> pumpLogin(WidgetTester tester) => tester.pumpApp(
    const LoginPage(),
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
  );

  FilledButton submitButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(const Key('auth.submit')));

  void stubSignIn(Future<Result<AppUser>> answer) => when(
    () => repository.signInWithEmail(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) => answer);

  testWidgets('shows validation error and disables submit for invalid email', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.enterText(find.byKey(const Key('auth.email')), 'not-an-email');
    await tester.enterText(find.byKey(const Key('auth.password')), '12345678');
    await tester.pump();

    expect(find.text('Email invalide'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);
  });

  testWidgets('shows spinner while submitting', (tester) async {
    // Never completes: the request stays in flight.
    stubSignIn(Completer<Result<AppUser>>().future);
    await pumpLogin(tester);

    await tester.enterText(
      find.byKey(const Key('auth.email')),
      'alice@spotshare.app',
    );
    await tester.enterText(find.byKey(const Key('auth.password')), '12345678');
    await tester.pump();
    expect(submitButton(tester).onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const Key('auth.submit')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(submitButton(tester).onPressed, isNull);
  });

  testWidgets('shows the translated Firebase error in a snackbar', (
    tester,
  ) async {
    stubSignIn(Future.value(const Err(AuthFailure('invalid-credential'))));
    await pumpLogin(tester);

    await tester.enterText(find.byKey(const Key('auth.email')), fakeUser.email);
    await tester.enterText(find.byKey(const Key('auth.password')), '12345678');
    await tester.pump();
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    expect(find.text('Email ou mot de passe incorrect'), findsOneWidget);
  });

  testWidgets('shows no error when the Google picker is cancelled', (
    tester,
  ) async {
    when(repository.signInWithGoogle)
        .thenAnswer((_) async => const Err(AuthFailure('cancelled')));
    await pumpLogin(tester);

    await tester.tap(find.byKey(const Key('auth.google')));
    await tester.pumpAndSettle();

    verify(repository.signInWithGoogle).called(1);
    expect(find.byType(SnackBar), findsNothing);
  });
}
