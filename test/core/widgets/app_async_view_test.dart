import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/widgets/app_async_view.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/core/widgets/app_loader.dart';

import '../../helpers/pump_app.dart';

void main() {
  Widget view(AsyncValue<String> value, {VoidCallback? onRetry}) {
    return Scaffold(
      body: AppAsyncView<String>(
        value: value,
        data: Text.new,
        onRetry: onRetry,
      ),
    );
  }

  testWidgets('shows loader on AsyncLoading', (tester) async {
    await tester.pumpApp(view(const AsyncLoading()));

    expect(find.byType(AppLoader), findsOneWidget);
    expect(find.byType(AppErrorView), findsNothing);
  });

  testWidgets('shows data builder on AsyncData', (tester) async {
    await tester.pumpApp(view(const AsyncData('hello')));

    expect(find.text('hello'), findsOneWidget);
    expect(find.byType(AppLoader), findsNothing);
  });

  testWidgets('shows error view with retry on AsyncError', (tester) async {
    var retried = false;
    await tester.pumpApp(
      view(
        AsyncError(Exception('boom'), StackTrace.empty),
        onRetry: () => retried = true,
      ),
    );

    expect(find.byType(AppErrorView), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    expect(retried, isTrue);
  });

  testWidgets('animates from loading to data', (tester) async {
    await tester.pumpApp(view(const AsyncLoading()));
    await tester.pumpApp(view(const AsyncData('hello')));

    // Mid-animation, both the outgoing and incoming children are present.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(AppLoader), findsOneWidget);
    expect(find.text('hello'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(AppLoader), findsNothing);
    expect(find.text('hello'), findsOneWidget);
  });
}
