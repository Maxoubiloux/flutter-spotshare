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
import 'package:spotshare/features/spot/data/mappers/spot_draft_mapper.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/sync/data/handlers/create_spot_handler.dart';
import 'package:spotshare/features/sync/data/handlers/spot_photo_uploader.dart';
import 'package:spotshare/features/sync/data/handlers/update_spot_handler.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/sync_helpers.dart';

class _MockMedia extends Mock implements MediaRepository {}

class _MockUploads extends Mock implements PhotoUploadRepository {}

const _photo = LocalPhoto(path: '/tmp/photo.jpg', width: 0, height: 0);

void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;
  late _MockMedia media;
  late _MockUploads uploads;
  late SpotRemoteDataSource remote;
  late SpotPhotoUploader uploader;
  late CreateSpotHandler handler;

  setUpAll(() => registerFallbackValue(_photo));

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    media = _MockMedia();
    uploads = _MockUploads();
    when(() => media.compress(any()))
        .thenAnswer((_) async => const Success(_photo));
    when(() => media.thumbnail(any()))
        .thenAnswer((_) async => const Success(_photo));
    when(() => media.deleteLocal(any())).thenAnswer((_) async {});
    // The URL holds the Storage path, as with Firebase.
    when(
      () => uploads.upload(
        localPath: any(named: 'localPath'),
        storagePath: any(named: 'storagePath'),
      ),
    ).thenAnswer(
      (call) => Stream.value(
        UploadDone('https://x/${call.namedArguments[#storagePath]}'),
      ),
    );
    remote = SpotRemoteDataSource(firestore);
    uploader = SpotPhotoUploader(PreparePhotosForUpload(media), uploads);
    handler = CreateSpotHandler(remote, db.spotDao, uploader, media);
    // The row written when the user created the spot.
    await db.spotDao.upsert(
      fakeSpot
          .copyWith(
            id: 's1',
            photoUrls: [],
            thumbUrl: null,
            localPhotoPaths: validDraft.localPhotoPaths,
            isPendingSync: true,
          )
          .toCompanion(fixedNow),
    );
  });
  tearDown(() => db.close());

  PendingOp op(PendingOpType type, String id, SpotDraft draft) => testOp(
    id,
    type: type,
    entityId: 's1',
    payload: {...draft.toJson(), 'authorName': 'Alice'},
  );
  final create = op(PendingOpType.createSpot, 'op1', validDraft);

  Future<Map<String, dynamic>> onServer() async =>
      (await firestore.doc('spots/s1').get()).data()!;

  test('uploads photos then writes spot with same id', () async {
    await handler.run(create);

    final data = await onServer();
    expect(data['photoUrls'], ['https://x/spots/u1/s1/op1_0.jpg']);
    expect(data['thumbUrl'], 'https://x/spots/u1/s1/op1_thumb.jpg');
    expect(data['authorId'], 'u1');
    expect(data['authorName'], 'Alice');
    expect(data['likesCount'], 0);
    expect((data['geo'] as Map)['geohash'], isNotEmpty);

    final row = (await db.spotDao.getAll()).single;
    expect(row.isPendingSync, isFalse);
    expect(row.photoUrls, data['photoUrls']);
    expect(row.localPhotoPaths, isEmpty);
    verify(() => media.deleteLocal('/tmp/photo.jpg')).called(1);
  });

  test('running twice does not duplicate the spot', () async {
    await handler.run(create);
    // Counted meanwhile by the Cloud Function.
    await firestore.doc('spots/s1').update({'likesCount': 2});
    await handler.run(create);

    expect((await firestore.collection('spots').get()).docs, hasLength(1));
    // Not written again: the counters are intact, no second upload.
    expect((await onServer())['likesCount'], 2);
    verify(
      () => uploads.upload(
        localPath: any(named: 'localPath'),
        storagePath: any(named: 'storagePath'),
      ),
    ).called(2); // One photo and its thumbnail.
  });

  test('a failed upload writes nothing and keeps the local photo', () async {
    when(
      () => uploads.upload(
        localPath: any(named: 'localPath'),
        storagePath: any(named: 'storagePath'),
      ),
    ).thenAnswer((_) => Stream.value(const UploadFailed(NetworkFailure())));

    await expectLater(handler.run(create), throwsA(isA<NetworkFailure>()));
    expect((await firestore.doc('spots/s1').get()).exists, isFalse);
    expect((await db.spotDao.getAll()).single.isPendingSync, isTrue);
    verifyNever(() => media.deleteLocal(any()));
  });

  group('UpdateSpotHandler', () {
    late UpdateSpotHandler update;
    setUp(() async {
      update = UpdateSpotHandler(remote, db.spotDao, uploader, media);
      await handler.run(create);
      await firestore.doc('spots/s1').update({'likesCount': 3});
    });

    test('keeps counters, online photos and thumbnail', () async {
      final before = await onServer();
      await update.run(
        op(
          PendingOpType.updateSpot,
          'op2',
          validDraft.copyWith(
            title: 'Titre modifié',
            photoUrls: (before['photoUrls'] as List).cast(),
          ),
        ),
      );

      final data = await onServer();
      expect(data['title'], 'Titre modifié');
      expect(data['likesCount'], 3);
      expect(data['photoUrls'], [
        'https://x/spots/u1/s1/op1_0.jpg',
        'https://x/spots/u1/s1/op2_0.jpg',
      ]);
      expect(data['thumbUrl'], before['thumbUrl']);
    });

    test('running twice does not add the photos twice', () async {
      final edit = op(PendingOpType.updateSpot, 'op2', validDraft);
      await update.run(edit);
      // The local files are deleted after the first run.
      when(() => media.compress(any()))
          .thenAnswer((_) async => const Err(UnknownFailure('media')));
      await update.run(edit);
      expect((await onServer())['photoUrls'], hasLength(1));
    });

    test('reports a spot deleted meanwhile', () async {
      await firestore.doc('spots/s1').delete();
      await expectLater(
        update.run(op(PendingOpType.updateSpot, 'op2', validDraft)),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
