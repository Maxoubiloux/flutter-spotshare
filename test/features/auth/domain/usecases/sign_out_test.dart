import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_out.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('SignOut delegates to repository', () async {
    final repository = MockAuthRepository();
    when(repository.signOut).thenAnswer((_) async => const Success(null));

    final result = await SignOut(repository)();

    expect(result, isA<Success<void>>());
    verify(repository.signOut).called(1);
  });
}
