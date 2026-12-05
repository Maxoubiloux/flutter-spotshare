import 'package:freezed_annotation/freezed_annotation.dart';

part 'local_photo.freezed.dart';

/// A photo stored on the device, in the app documents folder (it survives
/// a restart, unlike the picker's temporary file).
@freezed
abstract class LocalPhoto with _$LocalPhoto {
  const factory LocalPhoto({
    required String path,
    required int width,
    required int height,
  }) = _LocalPhoto;
}

/// Where a new photo comes from.
enum PhotoSource { camera, gallery }
