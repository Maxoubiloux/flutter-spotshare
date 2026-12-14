// Pure Dart: the state of the annotation editor.
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';

part 'annotation_state.freezed.dart';

/// Everything the annotation editor displays, immutable.
@freezed
abstract class AnnotationState with _$AnnotationState {
  const factory AnnotationState({
    /// Finished strokes, oldest first.
    @Default(<Stroke>[]) List<Stroke> strokes,

    /// Strokes removed by undo, the most recent last (popped by redo).
    @Default(<Stroke>[]) List<Stroke> redoStack,

    /// Stroke being drawn (finger still on the screen), `null` otherwise.
    Stroke? current,

    /// Colour and width of the next stroke.
    @Default(0xFFE53935) int colorValue,
    @Default(6) double width,
  }) = _AnnotationState;

  const AnnotationState._();

  bool get canUndo => strokes.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;
}
