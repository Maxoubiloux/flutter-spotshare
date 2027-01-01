import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/network/connectivity_providers.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/entities/sync_status.dart';
import 'package:spotshare/features/sync/presentation/sync_providers.dart';
import 'package:spotshare/features/sync/presentation/widgets/offline_banner.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/sync_helpers.dart';

void main() {
  Future<void> pumpBanner(
    WidgetTester tester, {
    required bool online,
    SyncStatus status = const SyncStatus.idle(),
    List<PendingOp> ops = const [],
  }) async {
    await tester.pumpApp(
      const Scaffold(body: Column(children: [OfflineBanner()])),
      overrides: [
        isOnlineProvider.overrideWithValue(AsyncData(online)),
        syncStatusProvider.overrideWithValue(AsyncData(status)),
        pendingOpsProvider.overrideWithValue(AsyncData(ops)),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows offline message when offline', (tester) async {
    await pumpBanner(tester, online: false);
    expect(
      find.text('Hors ligne — vos actions seront envoyées plus tard'),
      findsOneWidget,
    );
  });

  testWidgets('hides when online and nothing pending', (tester) async {
    await pumpBanner(tester, online: true);
    expect(find.byType(Text), findsNothing);
    expect(tester.getSize(find.byType(OfflineBanner)).height, 0);
  });

  testWidgets('shows the number of waiting actions', (tester) async {
    await pumpBanner(tester, online: true, status: const SyncStatus.pending(2));
    expect(find.text('2 actions en attente'), findsOneWidget);
  });

  testWidgets('a failure opens the list of refused actions', (tester) async {
    await pumpBanner(
      tester,
      online: true,
      status: const SyncStatus.failed(1),
      ops: [
        testOp(
          'a',
          type: PendingOpType.createSpot,
          attempts: PendingOp.failedForGood,
          payload: {'title': 'Mon café'},
        ),
      ],
    );
    await tester.tap(find.text("Certaines actions n'ont pas pu être envoyées"));
    await tester.pumpAndSettle();

    expect(find.text("Création d'un spot"), findsOneWidget);
    expect(find.text('Mon café'), findsOneWidget);
    expect(find.byTooltip('Réessayer'), findsOneWidget);
    expect(find.byTooltip('Abandonner'), findsOneWidget);
  });
}
