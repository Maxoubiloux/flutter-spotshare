import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/media/domain/usecases/pick_photo.dart';

class _MockMediaRepository extends Mock implements MediaRepository {}

void main() {
  const raw = LocalPhoto(
    path: '/docs/pending_photos/a.jpg',
    width: 2048,
    height: 1536,
  );
  const small = LocalPhoto(
    path: '/docs/pending_photos/a.jpg',
    width: 1600,
    height: 1200,
  );

  late _MockMediaRepository repository;
  late PickPhoto pickPhoto;

  setUpAll(() {
    registerFallbackValue(raw);
    registerFallbackValue(PhotoSource.camera);
  });

  setUp(() {
    repository = _MockMediaRepository();
    pickPhoto = PickPhoto(repository);
  });

  test('returns null when user cancels', () async {
    when(() => repository.pick(any()))
        .thenAnswer((_) async => const Success(null));

    final result = await pickPhoto(PhotoSource.camera);

    expect((result as Success<LocalPhoto?>).value, isNull);
    verifyNever(() => repository.compress(any()));
  });

  test('passes the requested max width to the repository', () async {
    when(() => repository.pick(any(), maxWidth: any(named: 'maxWidth')))
        .thenAnswer((_) async => const Success(null));

    await pickPhoto(PhotoSource.gallery, maxWidth: 512);

    verify(() => repository.pick(PhotoSource.gallery, maxWidth: 512)).called(1);
  });

  test('compresses the picked photo', () async {
    when(() => repository.pick(any()))
        .thenAnswer((_) async => const Success(raw));
    when(() => repository.compress(raw))
        .thenAnswer((_) async => const Success(small));

    final result = await pickPhoto(PhotoSource.gallery);

    expect((result as Success<LocalPhoto?>).value, small);
  });

  test('propagates PermissionFailure', () async {
    when(() => repository.pick(any()))
        .thenAnswer((_) async => const Err(PermissionFailure('camera-denied')));

    final result = await pickPhoto(PhotoSource.camera);

    expect((result as Err).failure, isA<PermissionFailure>());
  });

  test('deletes the copy when compression fails', () async {
    when(() => repository.pick(any()))
        .thenAnswer((_) async => const Success(raw));
    when(() => repository.compress(raw))
        .thenAnswer((_) async => const Err(UnknownFailure('codec')));
    when(() => repository.deleteLocal(any())).thenAnswer((_) async {});

    final result = await pickPhoto(PhotoSource.camera);

    expect(result, isA<Err<LocalPhoto?>>());
    verify(() => repository.deleteLocal(raw.path)).called(1);
  });
}
