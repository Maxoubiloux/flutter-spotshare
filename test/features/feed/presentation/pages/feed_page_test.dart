import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/feed/presentation/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_page.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the empty state when there is no spot', (tester) async {
    await tester.pumpApp(
      const FeedPage(),
      overrides: [feedProvider.overrideWith((ref) => Stream.value(const []))],
    );
    await tester.pumpAndSettle();

    expect(find.text('Aucun spot pour l’instant'), findsOneWidget);
    expect(find.text('Tout'), findsOneWidget);
  });

  testWidgets('shows an error view with retry', (tester) async {
    await tester.pumpApp(
      const FeedPage(),
      overrides: [
        feedProvider.overrideWithValue(
          AsyncError(Exception('boom'), StackTrace.empty),
        ),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.text('Réessayer'), findsOneWidget);
  });
}
