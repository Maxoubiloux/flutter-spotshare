import 'dart:io';
import 'dart:isolate';

import 'package:image/image.dart' as img;

/// JPEG decoding / encoding with the pure Dart `image` package.
///
/// Decoding a 12 MP photo takes hundreds of milliseconds: on the UI thread
/// that would freeze animations. Every method therefore runs its work in
/// `Isolate.run` (another thread with its own memory). Only paths and
/// numbers cross the isolate boundary, never image bytes.
class ImageCodecDataSource {
  const ImageCodecDataSource();

  /// Width and height of an image file.
  Future<(int, int)> size(String path) => Isolate.run(() => _size(path));

  /// Re-encodes [path] in place: EXIF rotation applied, at most [maxWidth]
  /// wide, JPEG [quality]. Returns the new size.
  Future<(int, int)> compress(
    String path, {
    int maxWidth = 1600,
    int quality = 85,
  }) => Isolate.run(() => _resize(path, path, maxWidth, quality));

  /// Writes a [width] px wide copy of [source] to [destination].
  Future<(int, int)> thumbnail(
    String source,
    String destination, {
    int width = 400,
    int quality = 80,
  }) => Isolate.run(() => _resize(source, destination, width, quality));
}

// Top-level functions: an isolate entry point must not capture `this`.

(int, int) _size(String path) {
  final image = _decode(path);
  return (image.width, image.height);
}

(int, int) _resize(String source, String destination, int maxWidth, int q) {
  // Camera photos are often stored sideways with an EXIF "rotate" flag:
  // bake it into the pixels, since the JPEG we write has no EXIF.
  var image = img.bakeOrientation(_decode(source));
  if (image.width > maxWidth) image = img.copyResize(image, width: maxWidth);
  // Written next to the target then renamed: a rename is atomic, so the
  // app being killed mid-write never leaves a truncated photo.
  final temporary = File('$destination.tmp')
    ..writeAsBytesSync(img.encodeJpg(image, quality: q));
  temporary.renameSync(destination);
  return (image.width, image.height);
}

img.Image _decode(String path) {
  final image = img.decodeImage(File(path).readAsBytesSync());
  if (image == null) throw FormatException('Unsupported image', path);
  return image;
}
