import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/spot/data/repositories/fake_spot_repository.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:uuid/uuid.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  late FakeSpotRepository repository;

  setUp(() {
    // The clock is one hour after the seed: a created spot is the newest.
    repository = FakeSpotRepository(
      uuid: const Uuid(),
      clock: () => fixedNow.add(const Duration(hours: 1)),
      seed: fakeSpots,
    );
  });

  tearDown(() => repository.dispose());

  test('watchFeed emits newest first and respects limit', () async {
    final feed = await repository.watchFeed(limit: 5).first;

    expect(feed, hasLength(5));
    expect(feed.map((s) => s.id), fakeSpots.take(5).map((s) => s.id));
    for (var i = 1; i < feed.length; i++) {
      expect(feed[i - 1].createdAt.isAfter(feed[i].createdAt), isTrue);
    }
  });

  test('watchFeed filters by category', () async {
    final feed = await repository
        .watchFeed(limit: 20, category: SpotCategory.park)
        .first;

    expect(feed, hasLength(2));
    expect(feed.every((s) => s.category == SpotCategory.park), isTrue);
  });

  test('create emits the new spot in watchFeed', () async {
    final emissions = <List<Spot>>[];
    final subscription = repository.watchFeed(limit: 3).listen(emissions.add);

    final result = await repository.create(validDraft);
    await pumpEventQueue();

    final created = (result as Success<Spot>).value;
    expect(created.title, validDraft.title);
    expect(created.photoUrls, validDraft.localPhotoPaths);
    expect(created.authorId, FakeSpotRepository.currentUserId);
    expect(emissions, hasLength(2));
    expect(emissions.last.first.id, created.id);
    await subscription.cancel();
  });

  test('create rejects an invalid draft', () async {
    final result = await repository.create(validDraft.copyWith(title: 'a'));

    expect(result, isA<Err<Spot>>());
    expect((result as Err<Spot>).failure, isA<ValidationFailure>());
  });

  test('update keeps the id and emits in watchSpot', () async {
    final emissions = <Spot?>[];
    final subscription = repository
        .watchSpot(fakeSpot.id)
        .listen(emissions.add);

    final result = await repository.update(
      validDraft.copyWith(id: fakeSpot.id, title: 'Titre modifié'),
    );
    await pumpEventQueue();

    final updated = (result as Success<Spot>).value;
    expect(updated.id, fakeSpot.id);
    expect(updated.likesCount, fakeSpot.likesCount);
    expect(updated.updatedAt, isNotNull);
    expect(emissions.last?.title, 'Titre modifié');
    await subscription.cancel();
  });

  test('update and delete return NotFoundFailure for an unknown id', () async {
    final update = await repository.update(validDraft.copyWith(id: 'nope'));
    final delete = await repository.delete('nope');

    expect((update as Err).failure, isA<NotFoundFailure>());
    expect((delete as Err).failure, isA<NotFoundFailure>());
  });

  test('delete removes the spot', () async {
    await repository.delete(fakeSpot.id);

    expect(await repository.watchSpot(fakeSpot.id).first, isNull);
  });

  test('watchByAuthor only returns the author spots', () async {
    final spots = await repository
        .watchByAuthor(FakeSpotRepository.currentUserId)
        .first;

    expect(spots, hasLength(6));
    expect(
      spots.every((s) => s.authorId == FakeSpotRepository.currentUserId),
      isTrue,
    );
  });

  test('getNearby filters by radius', () async {
    // Sacré-Cœur: Montmartre spots are within 1 km, the others are not.
    const center = GeoPosition(48.8867, 2.3431);

    final result = await repository.getNearby(center: center, radiusKm: 1);

    final spots = (result as Success<List<Spot>>).value;
    expect(spots, isNotEmpty);
    expect(spots.length, lessThan(fakeSpots.length));
    expect(spots.first.id, 'demo-viewpoint-1'); // nearest first
    for (final spot in spots) {
      expect(haversineKm(center, spot.position), lessThanOrEqualTo(1));
    }
  });
}
