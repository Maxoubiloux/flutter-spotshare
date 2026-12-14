import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/annotation/domain/entities/stroke.dart';
import 'package:spotshare/features/annotation/presentation/controllers/annotation_controller.dart';

void main() {
  late ProviderContainer container;
  AnnotationController controller() =>
      container.read(annotationControllerProvider.notifier);

  setUp(() {
    container = ProviderContainer.test();
    // Keep the autoDispose provider alive for the whole test.
    container.listen(annotationControllerProvider, (_, _) {});
  });

  test('draws a stroke with the chosen colour and width', () {
    controller()
      ..setColor(0xFF000000)
      ..setWidth(12)
      ..start(const StrokePoint(0, 0))
      ..extend(const StrokePoint(0.5, 0.5))
      ..end();

    final state = container.read(annotationControllerProvider);
    expect(state.strokes.single.colorValue, 0xFF000000);
    expect(state.strokes.single.width, 12);
    expect(state.strokes.single.points, hasLength(2));
  });

  test('undo, redo and clear go through the reducer', () {
    controller()
      ..start(const StrokePoint(0, 0))
      ..end()
      ..undo();
    expect(container.read(annotationControllerProvider).canRedo, isTrue);

    controller().redo();
    expect(container.read(annotationControllerProvider).strokes, hasLength(1));

    controller().clear();
    expect(container.read(annotationControllerProvider).strokes, isEmpty);
  });
}
