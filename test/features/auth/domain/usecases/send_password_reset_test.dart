import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/usecases/send_password_reset.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset sendReset;

  setUp(() {
    repository = MockAuthRepository();
    sendReset = SendPasswordReset(repository);
  });

  test('does not call repository when email is invalid', () async {
    final result = await sendReset('nope');

    expect((result as Err).failure.message, 'email-invalid');
    verifyZeroInteractions(repository);
  });

  test('delegates a valid email to repository', () async {
    when(() => repository.sendPasswordReset(any()))
        .thenAnswer((_) async => const Success(null));

    final result = await sendReset('alice@spotshare.app');

    expect(result, isA<Success<void>>());
    verify(() => repository.sendPasswordReset('alice@spotshare.app')).called(1);
  });
}
