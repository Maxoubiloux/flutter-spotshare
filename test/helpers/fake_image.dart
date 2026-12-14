import 'dart:ui' as ui;

/// A small solid image built in memory, for painters and canvases under
/// test (no file nor asset to decode).
Future<ui.Image> fakeImage({int width = 10, int height = 10}) {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF808080),
  );
  return recorder.endRecording().toImage(width, height);
}
