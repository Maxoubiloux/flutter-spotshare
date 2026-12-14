import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';
import 'package:spotshare/features/annotation/presentation/annotation_painter.dart';

import '../../../helpers/fake_image.dart';

void main() {
  late ui.Image image;
  const stroke = Stroke(
    points: [StrokePoint(0, 0), StrokePoint(1, 1)],
    colorValue: 0xFFE53935,
    width: 6,
  );

  setUpAll(() async => image = await fakeImage());
  tearDownAll(() => image.dispose());

  test('shouldRepaint is true when strokes change', () {
    final strokes = [stroke];
    final old = AnnotationPainter(image: image, strokes: strokes);

    expect(
      AnnotationPainter(
        image: image,
        strokes: [...strokes, stroke],
      ).shouldRepaint(old),
      isTrue,
    );
    expect(
      AnnotationPainter(
        image: image,
        strokes: strokes,
        current: stroke,
      ).shouldRepaint(old),
      isTrue,
    );
  });

  test('shouldRepaint is false for identical inputs', () {
    final strokes = [stroke];
    final old = AnnotationPainter(image: image, strokes: strokes);

    expect(
      AnnotationPainter(image: image, strokes: strokes).shouldRepaint(old),
      isFalse,
    );
  });

  test('paints the image and every stroke without error', () {
    final recorder = ui.PictureRecorder();
    AnnotationPainter(
      image: image,
      strokes: const [stroke],
      current: stroke,
    ).paint(ui.Canvas(recorder), const ui.Size(100, 100));

    expect(recorder.endRecording(), isA<ui.Picture>());
  });
}
