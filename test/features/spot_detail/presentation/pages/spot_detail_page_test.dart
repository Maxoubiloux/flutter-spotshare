import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot_detail/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_gallery.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  final fixture = fakeSpot.copyWith(photoUrls: [], localPhotoPaths: []);

  testWidgets('shows loader then the spot information and average rating', (
    tester,
  ) async {
    final spot = fixture.copyWith(
      title: 'Jardin des Plantes',
      category: SpotCategory.park,
      address: '57 rue Cuvier, Paris',
      tags: ['balade'],
      ratingAvg: 4.5,
      ratingCount: 2,
    );
    final updates = StreamController<Spot?>.broadcast();
    addTearDown(updates.close);

    await tester.pumpApp(
      SpotDetailPage(spotId: spot.id),
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData(null)),
        spotProvider(spot.id).overrideWith((ref) => updates.stream),
        reviewsProvider(spot.id).overrideWithValue(const AsyncData([])),
      ],
    );
    expect(find.byType(AppLoader), findsOneWidget);

    updates.add(spot);
    await tester.pumpAndSettle();
    expect(find.text(spot.title), findsOneWidget);
    expect(find.text(spot.address), findsOneWidget);
    expect(find.text('balade'), findsOneWidget);
    expect(find.textContaining('4,5'), findsOneWidget);
  });

  testWidgets('shows not found when the spot is null', (tester) async {
    await tester.pumpApp(
      const SpotDetailPage(spotId: 'missing'),
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData(null)),
        spotProvider('missing').overrideWith((ref) => Stream.value(null)),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Ce spot n’existe plus'), findsOneWidget);
  });

  testWidgets('shows a network error and reloads when retry is pressed', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpApp(
      SpotDetailPage(spotId: fakeSpot.id),
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData(null)),
        reviewsProvider(fixture.id).overrideWithValue(const AsyncData([])),
        spotProvider(fixture.id).overrideWith((ref) {
          attempts++;
          return attempts == 1
              ? Stream.error(const NetworkFailure())
              : Stream.value(fixture);
        }),
      ],
    );
    await tester.pump();
    expect(find.text('Pas de connexion réseau'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Réessayer'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text(fakeSpot.title), findsOneWidget);
  });

  testWidgets('shows edit button only for the author', (tester) async {
    final spot = fixture.copyWith(authorId: fakeUser.uid);
    for (final isAuthor in [true, false]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpApp(
        SpotDetailPage(spotId: spot.id),
        overrides: [
          authStateProvider.overrideWithValue(
            AsyncData(
              isAuthor
                  ? fakeUser
                  : const AppUser(uid: 'visitor', email: 'visitor@example.com'),
            ),
          ),
          spotProvider(spot.id).overrideWithValue(AsyncData(spot)),
          isLikedProvider(spot.id).overrideWithValue(const AsyncData(false)),
          myReviewProvider(spot.id).overrideWithValue(const AsyncData(null)),
          reviewsProvider(spot.id).overrideWithValue(const AsyncData([])),
        ],
      );
      await tester.pumpAndSettle();
      expect(
        find.byTooltip('Modifier'),
        isAuthor ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets('places gallery and details side by side on an expanded screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 750));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final spot = fixture.copyWith(localPhotoPaths: ['/test-only/photo.jpg']);

    await tester.pumpApp(
      SpotDetailPage(spotId: spot.id, heroSource: 'grid'),
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData(null)),
        spotProvider(spot.id).overrideWithValue(AsyncData(spot)),
        reviewsProvider(spot.id).overrideWithValue(const AsyncData([])),
      ],
    );
    await tester.pumpAndSettle();

    final galleryRight = tester.getTopRight(find.byType(SpotGallery)).dx;
    final titleLeft = tester.getTopLeft(find.text(spot.title)).dx;
    expect(galleryRight, lessThan(titleLeft));
    expect(
      tester.widget<Hero>(find.byType(Hero)).tag,
      'grid-spot-${spot.id}-photo-0',
    );
  });
}
