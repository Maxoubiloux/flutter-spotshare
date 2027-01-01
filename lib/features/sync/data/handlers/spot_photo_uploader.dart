import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';
import 'package:spotshare/features/media/domain/usecases/prepare_photos_for_upload.dart';

/// Compresses and uploads the photos of a spot, plus its thumbnail.
class SpotPhotoUploader {
  const SpotPhotoUploader(this._prepare, this._uploads);

  /// An upload without any progress for this long is considered offline.
  static const _stalled = Duration(seconds: 60);

  final PreparePhotosForUpload _prepare;
  final PhotoUploadRepository _uploads;

  /// File names come from [opId]: a second try overwrites the files of the
  /// first one instead of leaving orphans, and an edition never touches the
  /// photos already online. Throws the [Failure] of the first failed step.
  Future<({List<String> urls, String thumbUrl})> upload({
    required String uid,
    required String spotId,
    required String opId,
    required List<String> paths,
  }) async {
    final prepared = unwrap(
      await _prepare([
        for (final path in paths) LocalPhoto(path: path, width: 0, height: 0),
      ]),
    );

    Future<String> send(String localPath, String name) async {
      final last = await _uploads
          .upload(
            localPath: localPath,
            storagePath: 'spots/$uid/$spotId/${opId}_$name.jpg',
          )
          .timeout(_stalled)
          .last;
      return switch (last) {
        UploadDone(:final url) => url,
        UploadFailed(:final failure) => throw failure,
        UploadRunning() => throw const UnknownFailure('upload'),
      };
    }

    return (
      urls: [
        for (final (index, photo) in prepared.photos.indexed)
          await send(photo.path, '$index'),
      ],
      thumbUrl: await send(prepared.thumbnail.path, 'thumb'),
    );
  }
}
