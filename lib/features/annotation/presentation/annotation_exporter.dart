import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/media/data/datasources/local_files_data_source.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:uuid/uuid.dart';

/// Turns what the editor shows (photo + strokes) into a JPEG file.
///
/// Lives in presentation, not data: it reads a [RenderRepaintBoundary],
/// i.e. the rendering tree of the screen.
class AnnotationExporter {
  // Private named parameters (Dart 3.12+): callers pass `media:`,
  // `files:` and `uuid:`.
  AnnotationExporter({
    required this._media,
    required this._files,
    required this._uuid,
  });

  final MediaRepository _media;
  final LocalFilesDataSource _files;
  final Uuid _uuid;

  /// Renders the [RepaintBoundary] of [boundaryKey] [imageWidth] pixels
  /// wide, then stores it as a compressed JPEG in `pending_photos`.
  ///
  /// The boundary is laid out at screen size (e.g. 390 logical pixels
  /// wide) but the photo is [imageWidth] pixels wide (up to 1600):
  /// rendering with `pixelRatio = imageWidth / boundaryWidth` re-paints
  /// the photo and the strokes at the photo's resolution, not the
  /// screen's. The strokes, stored normalised, land at the same place.
  ///
  /// The capture itself happens synchronously, as soon as this method is
  /// called: the caller may show a dialog right after.
  Future<Result<LocalPhoto>> export({
    required GlobalKey boundaryKey,
    required int imageWidth,
  }) async {
    final boundary = boundaryKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) {
      return const Err(UnknownFailure('annotation-export'));
    }
    String? path;
    try {
      final image = await boundary.toImage(
        pixelRatio: imageWidth / boundary.size.width,
      );
      // Read before dispose(): a disposed image can no longer be queried.
      final (width, height) = (image.width, image.height);
      final ByteData? png;
      try {
        png = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose(); // native memory: freed as soon as encoded
      }
      if (png == null) return const Err(UnknownFailure('annotation-export'));

      // Named .jpg from the start: compress() re-encodes the file IN PLACE
      // as JPEG (quality 85, off the UI thread), so once it returns the
      // name matches the content. The image package recognises the PNG
      // from its bytes, not from the extension.
      path = await _files.write(png.buffer.asUint8List(), '${_uuid.v4()}.jpg');
      final photo = LocalPhoto(path: path, width: width, height: height);
      final compressed = await _media.compress(photo);
      if (compressed is Err<LocalPhoto>) await _media.deleteLocal(path);
      return compressed;
    } on Exception catch (e) {
      if (path != null) await _media.deleteLocal(path);
      return Err(UnknownFailure('annotation-export', e));
    }
  }
}
