import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_up_with_email.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late SignUpWithEmail signUp;

  setUp(() {
    repository = MockAuthRepository();
    signUp = SignUpWithEmail(repository);
  });

  test('does not call repository when display name is too short', () async {
    final result = await signUp(
      email: 'alice@spotshare.app',
      password: '12345678',
      displayName: 'A',
    );

    expect((result as Err).failure.message, 'display-name-length');
    verifyZeroInteractions(repository);
  });

  test('delegates trimmed values to repository', () async {
    when(
      () => repository.signUpWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'),
        displayName: any(named: 'displayName'),
      ),
    ).thenAnswer((_) async => const Success(fakeUser));

    final result = await signUp(
      email: 'alice@spotshare.app ',
      password: '12345678',
      displayName: ' Alice ',
    );

    expect(result, isA<Success<Object>>());
    verify(
      () => repository.signUpWithEmail(
        email: 'alice@spotshare.app',
        password: '12345678',
        displayName: 'Alice',
      ),
    ).called(1);
  });
}
