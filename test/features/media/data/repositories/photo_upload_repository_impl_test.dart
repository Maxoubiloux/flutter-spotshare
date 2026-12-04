import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/media/data/datasources/storage_upload_data_source.dart';
import 'package:spotshare/features/media/data/repositories/photo_upload_repository_impl.dart';
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';

class _MockDataSource extends Mock implements StorageUploadDataSource {}

class _MockSnapshot extends Mock implements TaskSnapshot {}

TaskSnapshot _snapshot(TaskState state, int sent, int total) {
  final snapshot = _MockSnapshot();
  when(() => snapshot.state).thenReturn(state);
  when(() => snapshot.bytesTransferred).thenReturn(sent);
  when(() => snapshot.totalBytes).thenReturn(total);
  return snapshot;
}

void main() {
  const storagePath = 'spots/u1/s1/0.jpg';
  late _MockDataSource dataSource;
  late PhotoUploadRepositoryImpl repository;

  setUp(() {
    dataSource = _MockDataSource();
    repository = PhotoUploadRepositoryImpl(dataSource);
  });

  Stream<UploadProgress> upload() =>
      repository.upload(localPath: '/docs/a.jpg', storagePath: storagePath);

  test('emits running then done with url', () async {
    when(() => dataSource.upload(any(), any())).thenAnswer(
      (_) => Stream.fromIterable([
        _snapshot(TaskState.running, 50, 100),
        _snapshot(TaskState.success, 100, 100),
      ]),
    );
    when(() => dataSource.downloadUrl(storagePath))
        .thenAnswer((_) async => 'https://cdn/0.jpg');

    await expectLater(
      upload(),
      emitsInOrder([
        isA<UploadRunning>().having((u) => u.fraction, 'fraction', 0.5),
        isA<UploadDone>().having((u) => u.url, 'url', 'https://cdn/0.jpg'),
        emitsDone,
      ]),
    );
  });

  test('emits failed on storage exception', () async {
    when(() => dataSource.upload(any(), any())).thenAnswer(
      (_) => Stream.error(
        FirebaseException(plugin: 'firebase_storage', code: 'unauthorized'),
      ),
    );

    await expectLater(
      upload(),
      emitsInOrder([
        isA<UploadFailed>().having(
          (u) => u.failure,
          'failure',
          isA<PermissionFailure>(),
        ),
        emitsDone,
      ]),
    );
  });
}
