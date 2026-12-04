import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/features/media/data/datasources/image_codec_data_source.dart';
import 'package:spotshare/features/media/data/datasources/image_picker_data_source.dart';
import 'package:spotshare/features/media/data/datasources/local_files_data_source.dart';
import 'package:spotshare/features/media/data/datasources/storage_upload_data_source.dart';
import 'package:spotshare/features/media/data/repositories/media_repository_impl.dart';
import 'package:spotshare/features/media/data/repositories/photo_upload_repository_impl.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';
import 'package:spotshare/features/media/domain/usecases/pick_photo.dart';
import 'package:spotshare/features/media/domain/usecases/prepare_photos_for_upload.dart';
import 'package:spotshare/features/media/domain/usecases/upload_photo.dart';

// Dependency wiring of the media feature (capture, compression, upload).
// Used by the annotation editor (F32) and the spot editor (F33).

final mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => MediaRepositoryImpl(
    picker: ImagePickerDataSource(),
    files: LocalFilesDataSource(),
    codec: const ImageCodecDataSource(),
    uuid: ref.watch(uuidProvider),
  ),
);

final photoUploadRepositoryProvider = Provider<PhotoUploadRepository>(
  (ref) => PhotoUploadRepositoryImpl(
    StorageUploadDataSource(ref.watch(firebaseStorageProvider)),
  ),
);

final pickPhotoProvider = Provider<PickPhoto>(
  (ref) => PickPhoto(ref.watch(mediaRepositoryProvider)),
);

final preparePhotosForUploadProvider = Provider<PreparePhotosForUpload>(
  (ref) => PreparePhotosForUpload(ref.watch(mediaRepositoryProvider)),
);

final uploadPhotoProvider = Provider<UploadPhoto>(
  (ref) => UploadPhoto(ref.watch(photoUploadRepositoryProvider)),
);
