// Pure Dart: the whole editing logic, testable without Flutter.
import 'package:spotshare/features/annotation/domain/entities/annotation_state.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';

/// Pure functions `(state, event) -> new state` of the annotation editor.
///
/// Kept apart from the Notifier: no Riverpod, no Flutter, no side effect.
/// Each case is a plain unit test, and the Notifier only forwards calls.
/// Every function returns a NEW state (never mutates [s]): the painter
/// compares lists by identity to know whether it must repaint.
abstract final class AnnotationReducer {
  /// Finger down: starts a stroke with the current colour and width.
  static AnnotationState start(AnnotationState s, StrokePoint p) => s.copyWith(
    current: Stroke(points: [p], colorValue: s.colorValue, width: s.width),
  );

  /// Finger moves: adds a point to the stroke being drawn.
  static AnnotationState extend(AnnotationState s, StrokePoint p) {
    final current = s.current;
    if (current == null) return s;
    return s.copyWith(
      current: current.copyWith(points: [...current.points, p]),
    );
  }

  /// Finger up: the stroke joins [AnnotationState.strokes].
  ///
  /// A new stroke empties the redo stack (as in any editor: redo only makes
  /// sense right after undo).
  static AnnotationState end(AnnotationState s) {
    final current = s.current;
    if (current == null) return s;
    return s.copyWith(
      strokes: [...s.strokes, current],
      redoStack: const [],
      current: null,
    );
  }

  /// Moves the last stroke onto the redo stack.
  static AnnotationState undo(AnnotationState s) {
    if (!s.canUndo) return s;
    return s.copyWith(
      strokes: s.strokes.sublist(0, s.strokes.length - 1),
      redoStack: [...s.redoStack, s.strokes.last],
    );
  }

  /// Puts back the last undone stroke.
  static AnnotationState redo(AnnotationState s) {
    if (!s.canRedo) return s;
    return s.copyWith(
      strokes: [...s.strokes, s.redoStack.last],
      redoStack: s.redoStack.sublist(0, s.redoStack.length - 1),
    );
  }

  /// Removes every stroke; the chosen colour and width are kept.
  static AnnotationState clear(AnnotationState s) =>
      s.copyWith(strokes: const [], redoStack: const [], current: null);
}
