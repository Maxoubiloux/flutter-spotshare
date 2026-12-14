// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';

/// Takes or picks one photo, then compresses it right away so that the
/// previews and the annotation editor work on a light file.
class PickPhoto {
  const PickPhoto(this._repository);
  final MediaRepository _repository;

  /// `Success(null)` when the user cancels. [maxWidth]: see
  /// [MediaRepository.pick].
  Future<Result<LocalPhoto?>> call(PhotoSource source, {int? maxWidth}) async {
    final picked = await _repository.pick(source, maxWidth: maxWidth);
    // Cancelled (null) or failed: returned as is.
    if (picked case Success(value: final photo?)) {
      final compressed = await _repository.compress(photo);
      // Do not leave an unusable copy behind in pending_photos.
      if (compressed is Err) await _repository.deleteLocal(photo.path);
      return compressed;
    }
    return picked;
  }
}
