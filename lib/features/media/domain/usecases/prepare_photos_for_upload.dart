// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/entities/prepared_photos.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';

/// Compresses every photo of a spot and builds the thumbnail from the
/// first one (the cover photo).
class PreparePhotosForUpload {
  const PreparePhotosForUpload(this._repository);
  final MediaRepository _repository;

  Future<Result<PreparedPhotos>> call(List<LocalPhoto> photos) async {
    if (photos.isEmpty) {
      return const Err(ValidationFailure('photos-count', field: 'photos'));
    }
    final compressed = <LocalPhoto>[];
    for (final photo in photos) {
      switch (await _repository.compress(photo)) {
        case Success(:final value):
          compressed.add(value);
        case Err(:final failure):
          return Err(failure);
      }
    }
    return switch (await _repository.thumbnail(compressed.first)) {
      Success(value: final thumbnail) => Success(
        PreparedPhotos(photos: compressed, thumbnail: thumbnail),
      ),
      Err(:final failure) => Err(failure),
    };
  }
}
