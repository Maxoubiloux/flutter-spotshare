import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_in_with_email.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late SignInWithEmail signIn;

  setUp(() {
    repository = MockAuthRepository();
    signIn = SignInWithEmail(repository);
  });

  test('does not call repository when email is invalid', () async {
    final result = await signIn(email: 'not-an-email', password: '12345678');

    expect(result, isA<Err<Object>>());
    expect((result as Err).failure.message, 'email-invalid');
    verifyZeroInteractions(repository);
  });

  test('does not call repository when password is too short', () async {
    final result = await signIn(email: 'alice@spotshare.app', password: '123');

    expect((result as Err).failure.message, 'password-too-short');
    verifyZeroInteractions(repository);
  });

  test('delegates valid credentials to repository', () async {
    when(
      () => repository.signInWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Success(fakeUser));

    final result = await signIn(
      email: ' alice@spotshare.app ',
      password: '12345678',
    );

    expect((result as Success).value, fakeUser);
    // The email is trimmed before reaching Firebase.
    verify(
      () => repository.signInWithEmail(
        email: 'alice@spotshare.app',
        password: '12345678',
      ),
    ).called(1);
  });
}
