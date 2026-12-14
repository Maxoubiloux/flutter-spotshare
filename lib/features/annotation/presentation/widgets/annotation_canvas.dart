import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';
import 'package:spotshare/features/annotation/presentation/annotation_painter.dart';
import 'package:spotshare/features/annotation/presentation/controllers/annotation_controller.dart';

/// The photo, at its own aspect ratio, on which the user draws.
///
/// [boundaryKey] identifies the [RepaintBoundary] around the photo: the
/// exporter captures exactly that area (photo + strokes, nothing else).
class AnnotationCanvas extends StatelessWidget {
  const AnnotationCanvas({
    required this.image,
    required this.boundaryKey,
    super.key,
  });

  final ui.Image image;
  final GlobalKey boundaryKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      // Isolates the repaint of the drawing from the rest of the page (a
      // finger move only repaints this layer) and is the export target.
      child: RepaintBoundary(
        key: boundaryKey,
        child: AspectRatio(
          aspectRatio: image.width / image.height,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                _DrawingSurface(image: image, size: constraints.biggest),
          ),
        ),
      ),
    );
  }
}

/// Turns finger moves into strokes and paints them.
///
/// The only widget that watches the strokes: drawing rebuilds this small
/// subtree, never the page nor the toolbar.
class _DrawingSurface extends ConsumerWidget {
  const _DrawingSurface({required this.image, required this.size});

  final ui.Image image;
  final Size size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strokes = ref.watch(
      annotationControllerProvider.select((s) => s.strokes),
    );
    final current = ref.watch(
      annotationControllerProvider.select((s) => s.current),
    );
    final controller = ref.read(annotationControllerProvider.notifier);
    return GestureDetector(
      // Start the stroke where the finger touched, not after the few
      // pixels of "slop" a pan needs to be recognised.
      dragStartBehavior: DragStartBehavior.down,
      onPanStart: (d) => controller.start(normalize(d.localPosition, size)),
      onPanUpdate: (d) => controller.extend(normalize(d.localPosition, size)),
      onPanEnd: (_) => controller.end(),
      onPanCancel: controller.end,
      child: CustomPaint(
        size: size,
        painter: AnnotationPainter(
          image: image,
          strokes: strokes,
          current: current,
        ),
      ),
    );
  }
}

/// Converts a position in pixels into a point between 0 and 1.
///
/// Clamped: a finger sliding off the photo draws along its edge instead of
/// producing points outside of it.
@visibleForTesting
StrokePoint normalize(Offset position, Size size) => StrokePoint(
  (position.dx / size.width).clamp(0, 1),
  (position.dy / size.height).clamp(0, 1),
);
