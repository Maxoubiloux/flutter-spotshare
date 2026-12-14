import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/media/domain/usecases/pick_photo.dart';
import 'package:spotshare/features/media/presentation/media_providers.dart';
import 'package:spotshare/features/profile/domain/usecases/change_avatar.dart';
import 'package:spotshare/features/profile/presentation/controllers/avatar_controller.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

import '../../../../helpers/fixtures.dart';

class MockPickPhoto extends Mock implements PickPhoto {}

class MockChangeAvatar extends Mock implements ChangeAvatar {}

class MockMediaRepository extends Mock implements MediaRepository {}

void main() {
  const photo = LocalPhoto(path: '/docs/a.jpg', width: 512, height: 512);
  const url = 'https://example.com/avatar.jpg';
  late MockPickPhoto pickPhoto;
  late MockChangeAvatar changeAvatar;
  late MockMediaRepository media;
  late ProviderContainer container;
  late List<SubmitState> states;

  setUpAll(() => registerFallbackValue(PhotoSource.camera));

  setUp(() {
    pickPhoto = MockPickPhoto();
    changeAvatar = MockChangeAvatar();
    media = MockMediaRepository();
    when(() => media.deleteLocal(any())).thenAnswer((_) async {});
    container = ProviderContainer.test(
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData(fakeUser)),
        pickPhotoProvider.overrideWithValue(pickPhoto),
        changeAvatarProvider.overrideWithValue(changeAvatar),
        mediaRepositoryProvider.overrideWithValue(media),
      ],
    );
    states = [];
    container.listen(
      avatarControllerProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
  });

  Future<void> change() => container
      .read(avatarControllerProvider.notifier)
      .change(PhotoSource.gallery);

  test('captures at 512 px then uploads the photo', () async {
    when(() => pickPhoto(PhotoSource.gallery, maxWidth: 512))
        .thenAnswer((_) async => const Success(photo));
    when(() => changeAvatar(uid: 'u1', localPath: photo.path))
        .thenAnswer((_) async => const Success(url));

    await change();

    expect(states, [
      isA<SubmitInitial>(),
      isA<SubmitLoading>(),
      isA<SubmitSuccess>().having((state) => state.id, 'id', url),
    ]);
    verify(() => media.deleteLocal(photo.path)).called(1);
  });

  test('goes back to initial when the user cancels', () async {
    when(() => pickPhoto(any(), maxWidth: any(named: 'maxWidth')))
        .thenAnswer((_) async => const Success(null));

    await change();

    expect(states.last, isA<SubmitInitial>());
    verifyZeroInteractions(changeAvatar);
  });

  test('reports a refused permission', () async {
    when(
      () => pickPhoto(any(), maxWidth: any(named: 'maxWidth')),
    ).thenAnswer((_) async => const Err(PermissionFailure('gallery-denied')));

    await change();

    expect(
      states.last,
      isA<SubmitFailure>().having(
        (state) => state.failure.message,
        'message',
        'gallery-denied',
      ),
    );
    verifyZeroInteractions(changeAvatar);
  });
}
