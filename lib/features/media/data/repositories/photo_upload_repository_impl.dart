import 'dart:async';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/media/data/datasources/storage_upload_data_source.dart';
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';

/// [PhotoUploadRepository] backed by Firebase Storage.
class PhotoUploadRepositoryImpl implements PhotoUploadRepository {
  const PhotoUploadRepositoryImpl(this._dataSource);

  final StorageUploadDataSource _dataSource;

  @override
  Stream<UploadProgress> upload({
    required String localPath,
    required String storagePath,
  }) async* {
    try {
      await for (final snapshot in _dataSource.upload(localPath, storagePath)) {
        switch (snapshot.state) {
          case TaskState.running:
            final total = snapshot.totalBytes;
            yield UploadRunning(
              total > 0 ? snapshot.bytesTransferred / total : 0,
            );
          case TaskState.success:
            yield UploadDone(await _dataSource.downloadUrl(storagePath));
            return;
          case TaskState.canceled:
          case TaskState.error:
            yield const UploadFailed(UnknownFailure('upload'));
            return;
          case TaskState.paused:
            break;
        }
      }
    } on FirebaseException catch (e) {
      // Errors become a value: the stream itself never fails (see contract).
      yield UploadFailed(_mapStorageException(e));
    } on TimeoutException {
      yield const UploadFailed(NetworkFailure());
    } on Exception catch (e) {
      yield UploadFailed(UnknownFailure('upload', e));
    }
  }
}

/// Maps a Storage error code (`storage/...` prefix removed by FlutterFire).
Failure _mapStorageException(FirebaseException e) => switch (e.code) {
  'unauthorized' || 'unauthenticated' => const PermissionFailure(),
  'retry-limit-exceeded' => const NetworkFailure(),
  _ => UnknownFailure(e.code, e),
};
