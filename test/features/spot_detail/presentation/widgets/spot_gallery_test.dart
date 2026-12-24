import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/gallery_dots.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_gallery.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('scrolls horizontally through local photos without remote URLs', (
    tester,
  ) async {
    const paths = ['/test-only/first.jpg', '/test-only/second.jpg'];
    final spot = fakeSpot.copyWith(photoUrls: [], localPhotoPaths: paths);
    await tester.pumpApp(
      Scaffold(
        body: SpotGallery(spot: spot, heroSource: 'grid'),
      ),
    );

    final carousel = find.byType(SpotImage);
    final firstPhoto = find.byWidgetPredicate(
      (widget) => widget is SpotImage && widget.localPath == paths.first,
    );
    final secondPhoto = find.byWidgetPredicate(
      (widget) => widget is SpotImage && widget.localPath == paths.last,
    );
    expect(firstPhoto.hitTestable(), findsOneWidget);
    expect(
      tester.widget<Hero>(find.byType(Hero)).tag,
      'grid-spot-${spot.id}-photo-0',
    );
    expect(secondPhoto.hitTestable(), findsNothing);

    await tester.drag(carousel, const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(secondPhoto.hitTestable(), findsOneWidget);
    expect(tester.widget<GalleryDots>(find.byType(GalleryDots)).index, 1);
  });
}
