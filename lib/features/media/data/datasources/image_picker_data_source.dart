import 'package:image_picker/image_picker.dart';

/// Thin wrapper around `image_picker` (system camera and photo picker).
///
/// The photo is already reduced at capture (`maxWidth`, `imageQuality`) to
/// keep memory low. Returned files are temporary: the repository copies
/// them into the app documents.
class ImagePickerDataSource {
  ImagePickerDataSource([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  static const _maxWidth = 2048.0;
  static const _quality = 85;

  /// `null` when the user cancels. Throws a `PlatformException`
  /// (`camera_access_denied`, `photo_access_denied`) on refusal.
  ///
  /// [maxWidth] lowers the default 2048 px (e.g. 512 for an avatar).
  Future<XFile?> pickImage(ImageSource source, {double? maxWidth}) =>
      _picker.pickImage(
        source: source,
        maxWidth: maxWidth ?? _maxWidth,
        imageQuality: _quality,
      );

  /// Gallery multi-selection. image_picker requires a limit of at least 2.
  Future<List<XFile>> pickMultiImage(int limit) => _picker.pickMultiImage(
    maxWidth: _maxWidth,
    imageQuality: _quality,
    limit: limit,
  );

  Future<LostDataResponse> retrieveLostData() => _picker.retrieveLostData();
}
