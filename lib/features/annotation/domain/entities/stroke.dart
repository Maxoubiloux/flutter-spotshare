// Pure Dart: no Offset nor Color from Flutter in the domain.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'stroke.freezed.dart';

/// One point of a stroke, NORMALISED between 0 and 1 (fraction of the
/// photo's width and height).
///
/// Normalised coordinates do not depend on the size the photo is displayed
/// at: the drawing stays aligned when the screen rotates, and it is
/// rendered at full resolution on export.
@freezed
abstract class StrokePoint with _$StrokePoint {
  const factory StrokePoint(double x, double y) = _StrokePoint;
}

/// A line drawn with the finger, from touch-down to lift-off.
@freezed
abstract class Stroke with _$Stroke {
  const factory Stroke({
    required List<StrokePoint> points,

    /// ARGB colour as an int (e.g. `0xFFE53935`): Flutter's `Color` is not
    /// allowed in the domain.
    required int colorValue,

    /// Width in logical pixels of the editor.
    required double width,
  }) = _Stroke;
}
