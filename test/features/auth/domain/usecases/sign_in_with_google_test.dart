import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_in_with_google.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  test('SignInWithGoogle delegates to repository', () async {
    when(repository.signInWithGoogle)
        .thenAnswer((_) async => const Success(fakeUser));

    final result = await SignInWithGoogle(repository)();

    expect((result as Success).value, fakeUser);
  });
}
