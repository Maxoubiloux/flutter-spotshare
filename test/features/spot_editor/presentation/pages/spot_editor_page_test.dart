import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';

import '../../../../helpers/pump_app.dart';

const _title = Key('spotEditor.title');
const _submit = Key('spotEditor.submit');

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(_submit)).onPressed != null;

void main() {
  testWidgets('shows a title error and keeps submit disabled', (tester) async {
    await tester.pumpApp(const SpotEditorPage());

    await tester.enterText(find.byKey(_title), 'ab');
    await tester.pump();

    expect(
      tester.state<FormFieldState<String>>(find.byKey(_title)).hasError,
      isTrue,
    );
    expect(_enabled(tester), isFalse);
  });

  testWidgets('enables submit when the draft is complete', (tester) async {
    await tester.pumpApp(const SpotEditorPage());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SpotEditorPage)),
    );

    await tester.enterText(find.byKey(_title), 'Un beau spot');
    container.read(spotEditorControllerProvider(null).notifier)
      ..addPhoto('/tmp/missing.jpg')
      ..setLocation(lat: 48.85, lng: 2.35, address: 'Paris');
    await tester.pump();

    expect(_enabled(tester), isTrue);
  });
}
