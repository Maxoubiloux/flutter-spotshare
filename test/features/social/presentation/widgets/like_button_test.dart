import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/usecases/toggle_like.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/like_button.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump_app.dart';

class MockToggleLike extends Mock implements ToggleLike {}

void main() {
  final spot = fakeSpot.copyWith(likesCount: 3);
  late MockToggleLike toggleLike;

  setUp(() {
    toggleLike = MockToggleLike();
  });

  Future<void> pumpButton(WidgetTester tester) async {
    await tester.pumpApp(
      Scaffold(
        body: Center(child: LikeButton(spotId: spot.id)),
      ),
      overrides: [
        isLikedProvider(spot.id).overrideWith((ref) => Stream.value(false)),
        spotProvider(spot.id).overrideWith((ref) => Stream.value(spot)),
        toggleLikeProvider.overrideWithValue(toggleLike),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tapping toggles the icon and count', (tester) async {
    when(() => toggleLike(spot: spot, liked: true))
        .thenAnswer((_) async => const Success<void>(null));
    await pumpButton(tester);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.text("3 j'aime"), findsOneWidget);
    expect(find.byTooltip('Ajouter aux favoris'), findsOneWidget);

    await tester.tap(find.byKey(Key('like.${spot.id}')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    expect(find.text("4 j'aime"), findsOneWidget);
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
  });

  testWidgets('a failed like goes back and shows a snackbar', (tester) async {
    when(() => toggleLike(spot: spot, liked: true))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    await pumpButton(tester);

    await tester.tap(find.byKey(Key('like.${spot.id}')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.text("3 j'aime"), findsOneWidget);
    expect(find.text('Impossible de mettre à jour le favori'), findsOneWidget);
  });
}
