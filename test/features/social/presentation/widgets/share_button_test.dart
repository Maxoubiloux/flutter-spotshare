import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/deeplink/deep_link_parser.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/share_payload.dart';
import 'package:spotshare/features/social/domain/repositories/share_gateway.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/share_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

class _FakeGateway implements ShareGateway {
  SharePayload? payload;
  ShareOrigin? origin;

  @override
  Future<Result<void>> share(
    SharePayload payload, {
    ShareOrigin? origin,
  }) async {
    this.payload = payload;
    this.origin = origin;
    return const Success(null);
  }
}

void main() {
  late _FakeGateway gateway;
  setUp(() => gateway = _FakeGateway());

  Future<void> pumpButton(WidgetTester tester, Spot spot) => tester.pumpApp(
    Scaffold(
      body: Center(child: ShareButton(spotId: spot.id)),
    ),
    overrides: [
      spotProvider(spot.id).overrideWithValue(AsyncData(spot)),
      shareGatewayProvider.overrideWithValue(gateway),
    ],
  );

  testWidgets('tapping calls the share gateway with the spot link', (
    tester,
  ) async {
    await pumpButton(tester, fakeSpot);
    await tester.tap(find.byTooltip('Partager'));
    await tester.pump();

    final link = 'https://$deepLinkHost/spot/${fakeSpot.id}';
    expect(gateway.payload!.uri.toString(), link);
    expect(
      gateway.payload!.text,
      'Découvre « ${fakeSpot.title} » sur SpotShare : $link',
    );
    // Needed by the iPad popover.
    expect(gateway.origin!.width, greaterThan(0));
  });

  testWidgets('is disabled while the spot waits for sync', (tester) async {
    await pumpButton(tester, fakeSpot.copyWith(isPendingSync: true));
    await tester.tap(find.byTooltip('Partager'));
    await tester.pump();
    expect(gateway.payload, isNull);
  });
}
