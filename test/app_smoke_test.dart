import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/app.dart';

void main() {
  testWidgets('SpotShareApp builds without throwing', (tester) async {
    // Firebase is not initialised: the app shell must not depend on it.
    await tester.pumpWidget(const ProviderScope(child: SpotShareApp()));

    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
