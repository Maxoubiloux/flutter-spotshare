import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/profile/domain/usecases/change_avatar.dart';

import '../../../../helpers/mocks.dart';

void main() {
  const url = 'https://example.com/avatar.jpg';
  late MockProfileRepository repository;
  late ChangeAvatar changeAvatar;

  setUp(() {
    repository = MockProfileRepository();
    changeAvatar = ChangeAvatar(repository);
  });

  test('uploads then saves the avatar url', () async {
    when(() => repository.uploadAvatar('u1', '/tmp/a.jpg'))
        .thenAnswer((_) async => const Success(url));
    when(() => repository.updateProfile('u1', avatarUrl: url))
        .thenAnswer((_) async => const Success<void>(null));

    final result = await changeAvatar(uid: 'u1', localPath: '/tmp/a.jpg');

    expect(unwrap(result), url);
    verifyInOrder([
      () => repository.uploadAvatar('u1', '/tmp/a.jpg'),
      () => repository.updateProfile('u1', avatarUrl: url),
    ]);
  });

  test('does not update profile when upload fails', () async {
    when(() => repository.uploadAvatar('u1', '/tmp/a.jpg'))
        .thenAnswer((_) async => const Err(NetworkFailure()));

    final result = await changeAvatar(uid: 'u1', localPath: '/tmp/a.jpg');

    expect(result, isA<Err<String>>());
    verifyNever(
      () => repository.updateProfile(any(), avatarUrl: any(named: 'avatarUrl')),
    );
  });
}
