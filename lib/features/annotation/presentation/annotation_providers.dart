import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/features/annotation/presentation/annotation_exporter.dart';
import 'package:spotshare/features/media/data/datasources/local_files_data_source.dart';
import 'package:spotshare/features/media/presentation/media_providers.dart';

/// Widest image the editor works on: the photo is decoded at most this
/// wide, and the export has the same width (see AnnotationExporter).
const annotationMaxWidth = 1600;

/// The photo at [path], decoded into a GPU-ready [ui.Image] for the
/// painter.
///
/// Decoded at most [annotationMaxWidth] wide: a 12 MP photo decoded at full
/// size would take ~48 MB of memory for no visible gain on a phone. A
/// smaller photo keeps its own size (never upscaled).
final annotationImageProvider = FutureProvider.autoDispose
    .family<ui.Image, String>((ref, path) async {
      final bytes = await File(path).readAsBytes();
      // The buffer is disposed by the codec once it is created.
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (width, height) => width > annotationMaxWidth
            ? const ui.TargetImageSize(width: annotationMaxWidth)
            : ui.TargetImageSize(width: width, height: height),
      );
      final frame = await codec.getNextFrame();
      codec.dispose();
      final image = frame.image;
      // The editor was closed while decoding: nobody will use the image.
      if (!ref.mounted) {
        image.dispose();
        return image;
      }
      // A ui.Image holds native memory: free it with the editor.
      ref.onDispose(image.dispose);
      return image;
    });

final annotationExporterProvider = Provider.autoDispose<AnnotationExporter>(
  (ref) => AnnotationExporter(
    media: ref.watch(mediaRepositoryProvider),
    files: LocalFilesDataSource(),
    uuid: ref.watch(uuidProvider),
  ),
);
