import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/entities/prepared_photos.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/media/domain/usecases/prepare_photos_for_upload.dart';

class _MockMediaRepository extends Mock implements MediaRepository {}

LocalPhoto _photo(String name) => LocalPhoto(
  path: '/docs/pending_photos/$name.jpg',
  width: 1600,
  height: 1200,
);

void main() {
  late _MockMediaRepository repository;
  late PreparePhotosForUpload prepare;

  setUpAll(() => registerFallbackValue(_photo('fallback')));

  setUp(() {
    repository = _MockMediaRepository();
    prepare = PreparePhotosForUpload(repository);
    when(() => repository.compress(any())).thenAnswer(
      (invocation) async =>
          Success(invocation.positionalArguments.first as LocalPhoto),
    );
  });

  test('creates a thumbnail for the first photo', () async {
    final thumb = _photo('a_thumb');
    when(() => repository.thumbnail(any()))
        .thenAnswer((_) async => Success(thumb));

    final result = await prepare([_photo('a'), _photo('b')]);

    final prepared = (result as Success<PreparedPhotos>).value;
    expect(prepared.photos, hasLength(2));
    expect(prepared.thumbnail, thumb);
    verify(() => repository.thumbnail(_photo('a'))).called(1);
  });

  test('stops at the first compression failure', () async {
    when(() => repository.compress(_photo('b')))
        .thenAnswer((_) async => const Err(UnknownFailure('codec')));

    final result = await prepare([_photo('a'), _photo('b')]);

    expect((result as Err).failure, isA<UnknownFailure>());
    verifyNever(() => repository.thumbnail(any()));
  });

  test('refuses an empty list', () async {
    final result = await prepare(const []);

    expect((result as Err).failure, isA<ValidationFailure>());
  });
}
