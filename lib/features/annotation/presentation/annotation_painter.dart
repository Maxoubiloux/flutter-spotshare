import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';

/// Draws the photo, then the strokes on top of it.
///
/// Strokes are stored normalised (0..1): they are converted to pixels here,
/// with the size the canvas has right now. The same strokes are therefore
/// drawn at the right place on a phone, a tablet, after a rotation, and on
/// the full-resolution export.
class AnnotationPainter extends CustomPainter {
  AnnotationPainter({required this.image, required this.strokes, this.current});

  final ui.Image image;
  final List<Stroke> strokes;

  /// Stroke being drawn, painted above the finished ones.
  final Stroke? current;

  // Shared by every painter instance: a new painter is built at each
  // rebuild (each finger move), but no Paint is allocated per frame.
  // Only the colour and width change, right before each draw.
  static final Paint _imagePaint = Paint()
    ..filterQuality = FilterQuality.medium;
  static final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    // The whole photo, stretched to the canvas (whose aspect ratio is the
    // photo's, thanks to the AspectRatio around it).
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      _imagePaint,
    );
    for (final stroke in strokes) {
      _drawStroke(canvas, size, stroke);
    }
    final current = this.current;
    if (current != null) _drawStroke(canvas, size, current);
  }

  void _drawStroke(Canvas canvas, Size size, Stroke stroke) {
    if (stroke.points.isEmpty) return;
    final first = stroke.points.first;
    final path = Path()..moveTo(first.x * size.width, first.y * size.height);
    for (final p in stroke.points.skip(1)) {
      path.lineTo(p.x * size.width, p.y * size.height);
    }
    // A single point (a tap) would draw nothing: a zero-length segment
    // with a round cap draws a dot.
    if (stroke.points.length == 1) {
      path.lineTo(first.x * size.width, first.y * size.height);
    }
    _strokePaint
      ..color = Color(stroke.colorValue)
      ..strokeWidth = stroke.width;
    canvas.drawPath(path, _strokePaint);
  }

  /// Lists are compared by identity: the reducer builds a new list only
  /// when something changed, so this test is O(1).
  @override
  bool shouldRepaint(AnnotationPainter oldDelegate) =>
      oldDelegate.strokes != strokes ||
      oldDelegate.current != current ||
      oldDelegate.image != image;
}
