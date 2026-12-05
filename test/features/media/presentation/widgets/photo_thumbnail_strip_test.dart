import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/media/presentation/widgets/photo_thumbnail_strip.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  List<String> paths(int count) => [
    for (var i = 0; i < count; i++) '/docs/pending_photos/$i.jpg',
  ];

  Future<void> pumpStrip(
    WidgetTester tester, {
    required List<String> paths,
    void Function(int)? onRemove,
    int max = 6,
  }) => tester.pumpApp(
    Scaffold(
      body: PhotoThumbnailStrip(
        paths: paths,
        onRemove: onRemove ?? (_) {},
        onTap: (_) {},
        onAdd: () {},
        max: max,
      ),
    ),
  );

  testWidgets('hides add button when max photos reached', (tester) async {
    await pumpStrip(tester, paths: paths(2), max: 2);

    expect(find.byKey(const Key('media.add')), findsNothing);
  });

  testWidgets('shows add button below the max', (tester) async {
    await pumpStrip(tester, paths: paths(1), max: 2);

    expect(find.byKey(const Key('media.add')), findsOneWidget);
  });

  testWidgets('calls onRemove with index', (tester) async {
    int? removed;
    await pumpStrip(tester, paths: paths(3), onRemove: (i) => removed = i);

    await tester.tap(find.byKey(const Key('media.remove.1')));

    expect(removed, 1);
  });
}
