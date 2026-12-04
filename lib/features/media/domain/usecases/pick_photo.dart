// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';

/// Takes or picks one photo, then compresses it right away so that the
/// previews and the annotation editor work on a light file.
class PickPhoto {
  const PickPhoto(this._repository);
  final MediaRepository _repository;

  /// `Success(null)` when the user cancels.
  Future<Result<LocalPhoto?>> call(PhotoSource source) async {
    final picked = await _repository.pick(source);
    return switch (picked) {
      Success(value: final photo?) => _repository.compress(photo),
      // Cancelled (null) or failed: returned as is.
      _ => picked,
    };
  }
}
