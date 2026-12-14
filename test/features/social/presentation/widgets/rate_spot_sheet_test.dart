import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/review.dart';
import 'package:spotshare/features/social/domain/usecases/rate_spot.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/social/presentation/widgets/rate_spot_sheet.dart';

import '../../../../helpers/pump_app.dart';

class MockRateSpot extends Mock implements RateSpot {}

void main() {
  const spotId = 'spot-1';
  late MockRateSpot rateSpot;

  setUp(() {
    rateSpot = MockRateSpot();
    when(
      () => rateSpot(
        spotId: any(named: 'spotId'),
        value: any(named: 'value'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer((_) async => const Success<void>(null));
  });

  Future<void> openSheet(WidgetTester tester, {Review? myReview}) async {
    await tester.pumpApp(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => RateSpotSheet.show(context, spotId),
            child: const Text('Ouvrir'),
          ),
        ),
      ),
      overrides: [
        rateSpotProvider.overrideWithValue(rateSpot),
        myReviewProvider(spotId).overrideWith((ref) => Stream.value(myReview)),
      ],
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  FilledButton submitButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  testWidgets('submit is disabled until a star is selected', (tester) async {
    await openSheet(tester);
    expect(find.text('Noter ce spot'), findsOneWidget);
    expect(submitButton(tester).onPressed, isNull);

    await tester.tap(find.byKey(const Key('star.4')));
    await tester.pump();
    expect(submitButton(tester).onPressed, isNotNull);

    await tester.enterText(find.byType(TextField), 'Très calme');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    verify(() => rateSpot(spotId: spotId, value: 4, comment: 'Très calme'))
        .called(1);
    // The sheet closes after a successful rating.
    expect(find.text('Noter ce spot'), findsNothing);
  });

  testWidgets('is pre-filled with my existing review', (tester) async {
    await openSheet(
      tester,
      myReview: Review(
        spotId: spotId,
        userId: 'user-1',
        userName: 'Camille',
        value: 3,
        comment: 'Bof',
        createdAt: DateTime(2026, 12, 14),
      ),
    );

    expect(find.text('Bof'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byKey(const Key('star.3'))).isSelected,
      isTrue,
    );
    expect(
      tester.widget<IconButton>(find.byKey(const Key('star.4'))).isSelected,
      isFalse,
    );
    expect(submitButton(tester).onPressed, isNotNull);
  });

  testWidgets('stars have accessible labels and 48 dp targets', (tester) async {
    final semantics = tester.ensureSemantics();
    await openSheet(tester);

    expect(find.bySemanticsLabel('1 étoile'), findsOneWidget);
    expect(find.bySemanticsLabel('5 étoiles'), findsOneWidget);
    final size = tester.getSize(find.byKey(const Key('star.1')));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    semantics.dispose();
  });
}
