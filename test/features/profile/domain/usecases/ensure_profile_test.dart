import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/profile/domain/usecases/ensure_profile.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  test('delegates to the repository with the signed-in user', () async {
    final repository = MockProfileRepository();
    when(() => repository.ensureProfile(fakeUser))
        .thenAnswer((_) async => const Success<void>(null));

    final result = await EnsureProfile(repository)(fakeUser);

    expect(result, isA<Success<void>>());
    verify(() => repository.ensureProfile(fakeUser)).called(1);
  });
}
