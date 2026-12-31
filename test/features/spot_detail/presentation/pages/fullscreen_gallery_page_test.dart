import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/core/di/core_providers.dart';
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
    await tester.pump();
    await first.moveBy(const Offset(-30, 0));
    await second.moveBy(const Offset(30, 0));
    await first.moveBy(const Offset(-200, 0));
    await second.moveBy(const Offset(200, 0));
    await first.up();
    await second.up();
    await tester.pump();

    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(viewer.transformationController!.value.getMaxScaleOnAxis(), 4.0);

    await tester.tap(find.byTooltip('Photo précédente'));
    await tester.pumpAndSettle();
    expect(tester.widget<SpotImage>(image).localPath, paths.first);
  });

  testWidgets(
    'opens the selected photo, swipes and dismisses from the spot route',
    (tester) async {
      const paths = ['/test-only/first.jpg', '/test-only/second.jpg'];
      final spot = fakeSpot.copyWith(photoUrls: [], localPhotoPaths: paths);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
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
      await tester.pumpAndSettle();
      final photoButton = find
          .ancestor(
            of: find.byType(SpotImage).first,
            matching: find.byWidgetPredicate(
              (widget) => widget is GestureDetector && widget.onTap != null,
            ),
          )
          .first;
      await tester.tap(photoButton);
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
        matching: find.byType(InteractiveViewer),
      );
      await tester.fling(image, const Offset(420, 0), 1200);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SpotImage>(
              find.descendant(of: image, matching: find.byType(SpotImage)),
            )
            .localPath,
        paths.first,
      );

      await tester.drag(image, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(find.byType(FullscreenGalleryPage), findsOneWidget);

      await tester.drag(image, const Offset(0, 340));
      await tester.pumpAndSettle();
      expect(find.byType(FullscreenGalleryPage), findsNothing);
      expect(find.text(spot.title), findsOneWidget);
    },
  );
}
