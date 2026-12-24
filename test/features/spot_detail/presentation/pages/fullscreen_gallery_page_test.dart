import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';
import 'package:spotshare/features/spot_detail/presentation/pages/fullscreen_gallery_page.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('starts at the requested index and zooms up to four times', (
    tester,
  ) async {
    const paths = ['/test-only/first.jpg', '/test-only/second.jpg'];
    final spot = fakeSpot.copyWith(photoUrls: [], localPhotoPaths: paths);
    await tester.pumpApp(
      FullscreenGalleryPage(spotId: spot.id, initialIndex: 1),
      overrides: [spotProvider(spot.id).overrideWithValue(AsyncData(spot))],
    );

    final image = find.byType(SpotImage);
    expect(tester.widget<SpotImage>(image).localPath, paths.last);
    expect(find.text('Photo 2 sur 2'), findsOneWidget);

    final center = tester.getCenter(image);
    final first = await tester.startGesture(
      center - const Offset(20, 0),
      pointer: 1,
    );
    final second = await tester.startGesture(
      center + const Offset(20, 0),
      pointer: 2,
    );
    await first.moveBy(const Offset(-30, 0));
    await second.moveBy(const Offset(30, 0));
    await first.moveBy(const Offset(-200, 0));
    await second.moveBy(const Offset(200, 0));
    await first.up();
    await second.up();
    await tester.pump();

    final imageTransform = tester.widget<Transform>(
      find.ancestor(of: image, matching: find.byType(Transform)).first,
    );
    expect(imageTransform.transform.entry(0, 0), 4.0);

    await tester.tap(find.byTooltip('Photo précédente'));
    await tester.pump();
    expect(tester.widget<SpotImage>(image).localPath, paths.first);
  });

  testWidgets(
    'opens the selected photo, swipes and dismisses from the spot route',
    (tester) async {
      const paths = ['/test-only/first.jpg', '/test-only/second.jpg'];
      final spot = fakeSpot.copyWith(photoUrls: [], localPhotoPaths: paths);
      final container = ProviderContainer.test(
        overrides: [
          authStateProvider.overrideWithValue(AsyncData(fakeUser)),
          spotProvider(spot.id).overrideWithValue(AsyncData(spot)),
          reviewsProvider(spot.id).overrideWithValue(const AsyncData([])),
          isLikedProvider(spot.id).overrideWithValue(const AsyncData(false)),
          myReviewProvider(spot.id).overrideWithValue(const AsyncData(null)),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SpotShareApp(),
        ),
      );
      container.read(appRouterProvider).go(Routes.spot(spot.id));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pump();
      await tester.tap(find.byType(SpotImage).first);
      await tester.pumpAndSettle();

      expect(find.byType(FullscreenGalleryPage), findsOneWidget);
      expect(
        tester
            .widget<FullscreenGalleryPage>(find.byType(FullscreenGalleryPage))
            .initialIndex,
        1,
      );
      final image = find.descendant(
        of: find.byType(FullscreenGalleryPage),
        matching: find.byType(SpotImage),
      );
      await tester.drag(image, const Offset(180, 0));
      await tester.pumpAndSettle();
      expect(tester.widget<SpotImage>(image).localPath, paths.first);

      await tester.drag(image, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(find.byType(FullscreenGalleryPage), findsOneWidget);

      await tester.drag(image, const Offset(0, 180));
      await tester.pumpAndSettle();
      expect(find.byType(FullscreenGalleryPage), findsNothing);
      expect(find.text(spot.title), findsOneWidget);
    },
  );
}
