import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/annotation/domain/annotation_reducer.dart';
import 'package:spotshare/features/annotation/domain/entities/annotation_state.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';

/// State of the annotation editor.
///
/// Thin by design: every editing rule lives in [AnnotationReducer] (pure,
/// unit tested); this Notifier only forwards the gestures and toolbar taps
/// to it and publishes the new state.
class AnnotationController extends Notifier<AnnotationState> {
  @override
  AnnotationState build() => const AnnotationState();

  void start(StrokePoint p) => state = AnnotationReducer.start(state, p);
  void extend(StrokePoint p) => state = AnnotationReducer.extend(state, p);
  void end() => state = AnnotationReducer.end(state);
  void undo() => state = AnnotationReducer.undo(state);
  void redo() => state = AnnotationReducer.redo(state);
  void clear() => state = AnnotationReducer.clear(state);

  /// Colour of the next strokes, as an ARGB int.
  void setColor(int colorValue) =>
      state = state.copyWith(colorValue: colorValue);

  /// Width of the next strokes (2 to 20 logical pixels).
  void setWidth(double width) => state = state.copyWith(width: width);
}

/// autoDispose: the drawing is forgotten when the editor is closed, and
/// the next photo starts with a blank state.
final annotationControllerProvider =
    NotifierProvider.autoDispose<AnnotationController, AnnotationState>(
      AnnotationController.new,
    );
