import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';
import 'package:spotshare/features/media/domain/usecases/prepare_photos_for_upload.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/repositories/spot_repository_impl.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:uuid/uuid.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

class _MockMedia extends Mock implements MediaRepository {}

class _MockUploads extends Mock implements PhotoUploadRepository {}

const _photo = LocalPhoto(path: '/tmp/photo.jpg', width: 0, height: 0);

void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;
  late _MockMedia media;
  late _MockUploads uploads;
  late MockConnectivityService connectivity;

  setUpAll(() => registerFallbackValue(_photo));

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    media = _MockMedia();
    uploads = _MockUploads();
    connectivity = MockConnectivityService();
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(() => media.compress(any())).thenAnswer((_) async {
      return const Success(_photo);
    });
    when(() => media.thumbnail(any())).thenAnswer((_) async {
      return const Success(_photo);
    });
  });
  tearDown(() => db.close());

  SpotRepositoryImpl repository() => SpotRepositoryImpl(
    remote: SpotRemoteDataSource(firestore),
    local: db.spotDao,
    connectivity: connectivity,
    clock: () => fixedNow,
    preparePhotos: PreparePhotosForUpload(media),
    uploads: uploads,
    uuid: const Uuid(),
    currentAuthor: () => fakeUser,
  );

  void answerUpload(UploadProgress progress) => when(
    () => uploads.upload(
      localPath: any(named: 'localPath'),
      storagePath: any(named: 'storagePath'),
    ),
  ).thenAnswer((_) => Stream.value(progress));

  test('create uploads photos then writes the document with geohash', () async {
    answerUpload(const UploadDone('https://photo'));

    final result = await repository().create(validDraft);

    final spot = (result as Success<Spot>).value;
    final data = (await firestore.doc('spots/${spot.id}').get()).data()!;
    expect(data['authorId'], 'u1');
    expect(data['photoUrls'], ['https://photo']);
    expect((data['geo'] as Map)['geohash'], isNotEmpty);
    expect(data['likesCount'], 0);
    expect(await db.spotDao.getAll(), hasLength(1));
  });

  test('create maps a storage failure and writes nothing', () async {
    answerUpload(const UploadFailed(PermissionFailure()));

    final result = await repository().create(validDraft);

    expect((result as Err<Spot>).failure, isA<PermissionFailure>());
    expect((await firestore.collection('spots').get()).docs, isEmpty);
  });

  test('create refuses to run offline', () async {
    when(() => connectivity.isOnline).thenAnswer((_) async => false);

    final result = await repository().create(validDraft);

    expect((result as Err<Spot>).failure, isA<NetworkFailure>());
  });

  test('update keeps the counters and the existing photos', () async {
    answerUpload(const UploadDone('https://photo'));
    final created = (await repository().create(validDraft)) as Success<Spot>;
    final id = created.value.id;
    await firestore.doc('spots/$id').update({'likesCount': 3});

    final result = await repository().update(
      validDraft.copyWith(
        id: id,
        title: 'Titre modifié',
        localPhotoPaths: [],
        photoUrls: ['https://photo'],
      ),
    );

    expect((result as Success<Spot>).value.likesCount, 3);
    final data = (await firestore.doc('spots/$id').get()).data()!;
    expect(data['title'], 'Titre modifié');
    expect(data['likesCount'], 3);
    expect(data['photoUrls'], ['https://photo']);
  });
}
