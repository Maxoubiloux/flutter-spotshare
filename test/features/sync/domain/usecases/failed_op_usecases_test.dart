import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';
import 'package:spotshare/features/sync/domain/usecases/discard_op.dart';
import 'package:spotshare/features/sync/domain/usecases/retry_op.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/sync_helpers.dart';

class _MockOutbox extends Mock implements OutboxRepository {}

class _MockMedia extends Mock implements MediaRepository {}

void main() {
  late _MockOutbox outbox;
  late MockSpotRepository spots;
  late _MockMedia media;
  late DiscardOp discard;

  setUp(() {
    outbox = _MockOutbox();
    spots = MockSpotRepository();
    media = _MockMedia();
    discard = DiscardOp(outbox, spots, media);
    when(() => outbox.remove(any())).thenAnswer((_) async {});
    when(() => media.deleteLocal(any())).thenAnswer((_) async {});
    when(
      () => spots.discardLocalChanges(
        any(),
        neverPublished: any(named: 'neverPublished'),
      ),
    ).thenAnswer((_) async => ['/tmp/a.jpg']);
  });

  test('RetryOp puts the op back and synchronises', () async {
    when(() => outbox.retry(any())).thenAnswer((_) async {});
    var syncs = 0;
    await RetryOp(outbox, requestSync: () => syncs++)(testOp('a'));
    verify(() => outbox.retry('a')).called(1);
    expect(syncs, 1);
  });

  test('discarding a creation removes the spot and all its ops', () async {
    final create = testOp('create', type: PendingOpType.createSpot);
    when(outbox.watchOps).thenAnswer(
      (_) => Stream.value([
        create,
        testOp('like'),
        testOp('other', entityId: 'another-spot'),
      ]),
    );
    await discard(create);

    verify(() => outbox.remove('create')).called(1);
    verify(() => outbox.remove('like')).called(1);
    verifyNever(() => outbox.remove('other'));
    verify(() => spots.discardLocalChanges('spot', neverPublished: true))
        .called(1);
    verify(() => media.deleteLocal('/tmp/a.jpg')).called(1);
  });

  test('discarding an edition restores the published spot', () async {
    await discard(testOp('edit', type: PendingOpType.updateSpot));
    verify(() => outbox.remove('edit')).called(1);
    verify(() => spots.discardLocalChanges('spot', neverPublished: false))
        .called(1);
  });

  test('discarding a like only removes its op', () async {
    await discard(testOp('like'));
    verify(() => outbox.remove('like')).called(1);
    verifyZeroInteractions(spots);
  });
}
