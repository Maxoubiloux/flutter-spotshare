import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/profile/domain/usecases/update_profile.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockProfileRepository repository;
  late UpdateProfile updateProfile;

  setUp(() {
    repository = MockProfileRepository();
    updateProfile = UpdateProfile(repository);
  });

  test('rejects a bio longer than 280 characters', () async {
    final result = await updateProfile('u1', bio: 'a' * 281);

    expect(
      result,
      isA<Err<void>>().having(
        (err) => err.failure,
        'failure',
        isA<ValidationFailure>().having((f) => f.field, 'field', 'bio'),
      ),
    );
    verifyZeroInteractions(repository);
  });

  test('rejects an invalid display name', () async {
    final result = await updateProfile('u1', displayName: 'a');

    expect(result, isA<Err<void>>());
    verifyZeroInteractions(repository);
  });

  test('delegates valid changes to repository', () async {
    when(() => repository.updateProfile('u1', displayName: 'Alice', bio: 'Hi'))
        .thenAnswer((_) async => const Success<void>(null));

    final result = await updateProfile(
      'u1',
      displayName: '  Alice ',
      bio: ' Hi ',
    );

    expect(result, isA<Success<void>>());
    // Values are trimmed before being saved.
    verify(
      () => repository.updateProfile('u1', displayName: 'Alice', bio: 'Hi'),
    ).called(1);
  });
}
