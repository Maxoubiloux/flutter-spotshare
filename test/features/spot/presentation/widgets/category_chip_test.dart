import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the localized category label', (tester) async {
    // A Chip needs a Material ancestor, provided by the Scaffold of a page.
    const page = Scaffold(body: CategoryChip(category: SpotCategory.viewpoint));

    await tester.pumpApp(page);
    expect(find.text('Point de vue'), findsOneWidget);
    expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);

    await tester.pumpApp(page, locale: const Locale('en'));
    expect(find.text('Viewpoint'), findsOneWidget);
  });

  testWidgets('every category has a label', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: Column(
          children: [
            for (final c in SpotCategory.values) CategoryChip(category: c),
          ],
        ),
      ),
    );
    expect(find.byType(Chip), findsNWidgets(SpotCategory.values.length));
  });
}
