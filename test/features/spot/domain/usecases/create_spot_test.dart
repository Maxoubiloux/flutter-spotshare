import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/usecases/create_spot.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockSpotRepository repository;
  setUp(() => repository = MockSpotRepository());

  test('rejects invalid drafts without calling the repository', () async {
    final invalid = [
      validDraft.copyWith(title: 'ab'),
      validDraft.copyWith(localPhotoPaths: []),
      validDraft.copyWith(lat: null),
    ];
    for (final draft in invalid) {
      final result = await CreateSpot(repository)(draft);
      expect(result, isA<Err<Spot>>());
    }
    verifyZeroInteractions(repository);
  });

  test('delegates a valid draft with a trimmed title', () async {
    when(() => repository.create(validDraft))
        .thenAnswer((_) async => Success(fakeSpot));

    await CreateSpot(repository)(
      validDraft.copyWith(title: '  Nouveau spot  '),
    );

    verify(() => repository.create(validDraft)).called(1);
  });
}
