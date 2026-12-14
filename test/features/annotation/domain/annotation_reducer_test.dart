import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/annotation/domain/annotation_reducer.dart';
import 'package:spotshare/features/annotation/domain/entities/annotation_state.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';

void main() {
  /// A state holding one finished stroke from (0,0) to (1,1).
  AnnotationState drawOne(AnnotationState s, {double offset = 0}) {
    var next = AnnotationReducer.start(s, StrokePoint(offset, offset));
    next = AnnotationReducer.extend(next, const StrokePoint(1, 1));
    return AnnotationReducer.end(next);
  }

  test('start extend end produces one stroke', () {
    const initial = AnnotationState(colorValue: 0xFF000000, width: 10);

    var s = AnnotationReducer.start(initial, const StrokePoint(0.1, 0.2));
    s = AnnotationReducer.extend(s, const StrokePoint(0.3, 0.4));
    expect(s.current?.points, hasLength(2));
    expect(s.strokes, isEmpty);

    s = AnnotationReducer.end(s);

    expect(s.current, isNull);
    expect(s.strokes, [
      const Stroke(
        points: [StrokePoint(0.1, 0.2), StrokePoint(0.3, 0.4)],
        colorValue: 0xFF000000,
        width: 10,
      ),
    ]);
  });

  test('extend and end without start change nothing', () {
    const initial = AnnotationState();

    expect(
      AnnotationReducer.extend(initial, const StrokePoint(0, 0)),
      same(initial),
    );
    expect(AnnotationReducer.end(initial), same(initial));
  });

  test('undo moves last stroke to redo stack', () {
    final drawn = drawOne(drawOne(const AnnotationState()), offset: 0.5);
    final second = drawn.strokes.last;

    final s = AnnotationReducer.undo(drawn);

    expect(s.strokes, hasLength(1));
    expect(s.redoStack, [second]);
  });

  test('redo restores it', () {
    final drawn = drawOne(const AnnotationState());

    final s = AnnotationReducer.redo(AnnotationReducer.undo(drawn));

    expect(s.strokes, drawn.strokes);
    expect(s.redoStack, isEmpty);
  });

  test('undo and redo with empty stacks change nothing', () {
    const initial = AnnotationState();

    expect(AnnotationReducer.undo(initial), same(initial));
    expect(AnnotationReducer.redo(initial), same(initial));
  });

  test('new stroke clears redo stack', () {
    final undone = AnnotationReducer.undo(drawOne(const AnnotationState()));
    expect(undone.canRedo, isTrue);

    final s = drawOne(undone, offset: 0.5);

    expect(s.redoStack, isEmpty);
    expect(s.strokes, hasLength(1));
  });

  test('clear removes everything', () {
    final drawn = AnnotationReducer.undo(
      drawOne(drawOne(const AnnotationState(colorValue: 0xFFFFFFFF))),
    );

    final s = AnnotationReducer.clear(
      AnnotationReducer.start(drawn, const StrokePoint(0, 0)),
    );

    expect(s.strokes, isEmpty);
    expect(s.redoStack, isEmpty);
    expect(s.current, isNull);
    expect(s.colorValue, 0xFFFFFFFF);
  });
}
