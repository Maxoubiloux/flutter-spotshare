// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';

/// Photos on the device: capture, durable copy, compression.
abstract interface class MediaRepository {
  /// Takes or picks a photo and copies it into
  /// `<documents>/pending_photos/<uuid>.jpg`.
  ///
  /// `Success(null)` when the user cancels; `PermissionFailure` when the
  /// camera or the photo library access is refused. [maxWidth] (pixels)
  /// shrinks the photo at capture, e.g. 512 for an avatar.
  Future<Result<LocalPhoto?>> pick(PhotoSource source, {int? maxWidth});

  /// Gallery multi-selection, at most [max] photos.
  Future<Result<List<LocalPhoto>>> pickMultiple({required int max});

  /// Android may kill the app while the camera is open: the photo taken is
  /// then recovered at the next start. `Success(null)` if there is none.
  Future<Result<LocalPhoto?>> retrieveLostPhoto();

  /// Re-encodes as JPEG quality 85, at most 1600 px wide (off the UI
  /// thread).
  Future<Result<LocalPhoto>> compress(LocalPhoto photo);

  /// 400 px wide JPEG copy of [photo] (off the UI thread).
  Future<Result<LocalPhoto>> thumbnail(LocalPhoto photo);

  Future<void> deleteLocal(String path);
}
