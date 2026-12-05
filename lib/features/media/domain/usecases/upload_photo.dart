// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';

/// Uploads one photo and reports its progress.
class UploadPhoto {
  const UploadPhoto(this._repository);
  final PhotoUploadRepository _repository;

  Stream<UploadProgress> call({
    required String localPath,
    required String storagePath,
  }) => _repository.upload(localPath: localPath, storagePath: storagePath);
}
