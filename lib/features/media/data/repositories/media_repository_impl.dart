import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/data/datasources/image_codec_data_source.dart';
import 'package:spotshare/features/media/data/datasources/image_picker_data_source.dart';
import 'package:spotshare/features/media/data/datasources/local_files_data_source.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:uuid/uuid.dart';

/// [MediaRepository] on top of image_picker, the documents folder and the
/// `image` codec.
class MediaRepositoryImpl implements MediaRepository {
  // Private named parameters (Dart 3.12+): callers pass `picker:`,
  // `files:`, `codec:` and `uuid:`.
  MediaRepositoryImpl({
    required this._picker,
    required this._files,
    required this._codec,
    required this._uuid,
  });

  final ImagePickerDataSource _picker;
  final LocalFilesDataSource _files;
  final ImageCodecDataSource _codec;
  final Uuid _uuid;

  @override
  Future<Result<LocalPhoto?>> pick(PhotoSource source) => _guard(() async {
    final file = await _picker.pickImage(switch (source) {
      PhotoSource.camera => ImageSource.camera,
      PhotoSource.gallery => ImageSource.gallery,
    });
    return file == null ? null : _persist(file);
  });

  @override
  Future<Result<List<LocalPhoto>>> pickMultiple({required int max}) =>
      _guard(() async {
        // image_picker refuses a limit below 2: one photo is a single pick.
        if (max < 2) {
          final file = await _picker.pickImage(ImageSource.gallery);
          return [if (file != null) await _persist(file)];
        }
        final files = await _picker.pickMultiImage(max);
        return [for (final file in files.take(max)) await _persist(file)];
      });

  @override
  Future<Result<LocalPhoto?>> retrieveLostPhoto() => _guard(() async {
    final lost = await _picker.retrieveLostData();
    final file = lost.file;
    return lost.isEmpty || file == null ? null : _persist(file);
  });

  @override
  Future<Result<LocalPhoto>> compress(LocalPhoto photo) => _guard(() async {
    final (width, height) = await _codec.compress(photo.path);
    return photo.copyWith(width: width, height: height);
  });

  @override
  Future<Result<LocalPhoto>> thumbnail(LocalPhoto photo) => _guard(() async {
    final path = _files.sibling(photo.path, '_thumb');
    final (width, height) = await _codec.thumbnail(photo.path, path);
    return LocalPhoto(path: path, width: width, height: height);
  });

  @override
  Future<void> deleteLocal(String path) => _files.delete(path);

  /// Copies the picker's temporary file into `pending_photos/<uuid>.jpg`.
  Future<LocalPhoto> _persist(XFile file) async {
    final path = await _files.persist(file.path, '${_uuid.v4()}.jpg');
    final (width, height) = await _codec.size(path);
    return LocalPhoto(path: path, width: width, height: height);
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on PlatformException catch (e) {
      return Err(switch (e.code) {
        'camera_access_denied' => const PermissionFailure('camera-denied'),
        'photo_access_denied' => const PermissionFailure('gallery-denied'),
        _ => UnknownFailure(e.code, e),
      });
    } on Exception catch (e) {
      return Err(UnknownFailure('media', e));
    }
  }
}
