import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/annotation/domain/entities/annotation_state.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';
import 'package:spotshare/features/annotation/presentation/controllers/annotation_controller.dart';
import 'package:spotshare/features/annotation/presentation/widgets/annotation_canvas.dart';
import 'package:spotshare/features/annotation/presentation/widgets/annotation_toolbar.dart';

import '../../../../helpers/fake_image.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late ui.Image image;

  Future<void> pumpEditor(WidgetTester tester) async {
    // Building an image needs the real event loop, not the fake test clock.
    image = (await tester.runAsync(fakeImage))!;
    addTearDown(image.dispose);
    await tester.pumpApp(
      Scaffold(
        body: Column(
          children: [
            Expanded(
              child: AnnotationCanvas(image: image, boundaryKey: GlobalKey()),
            ),
            AnnotationToolbar(onDone: () {}),
          ],
        ),
      ),
    );
  }

  AnnotationState stateOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(AnnotationCanvas)))
          .read(annotationControllerProvider);

  testWidgets('dragging on the canvas adds a stroke', (tester) async {
    await pumpEditor(tester);

    await tester.drag(find.byType(AnnotationCanvas), const Offset(60, 40));
    await tester.pump();

    final state = stateOf(tester);
    expect(state.strokes, hasLength(1));
    expect(state.current, isNull);
    // Every point is normalised, whatever the canvas size on screen.
    for (final p in state.strokes.single.points) {
      expect(p.x, inInclusiveRange(0, 1));
      expect(p.y, inInclusiveRange(0, 1));
    }
  });

  testWidgets('undo button removes the stroke, redo puts it back', (
    tester,
  ) async {
    await pumpEditor(tester);
    await tester.drag(find.byType(AnnotationCanvas), const Offset(60, 40));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.undo));
    await tester.pump();
    expect(stateOf(tester).strokes, isEmpty);

    await tester.tap(find.byIcon(Icons.redo));
    await tester.pump();
    expect(stateOf(tester).strokes, hasLength(1));
  });

  testWidgets('tapping a colour selects it for the next stroke', (
    tester,
  ) async {
    await pumpEditor(tester);

    await tester.tap(find.byKey(Key('annotation.color.${0xFF000000}')));
    await tester.pump();

    expect(stateOf(tester).colorValue, 0xFF000000);
  });

  test('normalize clamps positions outside the canvas', () {
    const size = Size(200, 100);

    expect(normalize(const Offset(100, 50), size), const StrokePoint(0.5, 0.5));
    expect(normalize(const Offset(-10, 150), size), const StrokePoint(0, 1));
  });
}
