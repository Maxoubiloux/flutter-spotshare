import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/sync/data/repositories/outbox_repository_impl.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/sync_helpers.dart';

void main() {
  late AppDatabase db;
  late OutboxRepositoryImpl outbox;
  String? uid;

  setUp(() {
    uid = 'u1';
    db = AppDatabase(NativeDatabase.memory());
    outbox = testOutbox(db, currentUid: () => uid);
  });
  tearDown(() => db.close());

  DateTime at(int minutes) => fixedNow.add(Duration(minutes: minutes));

  test('next returns ops by creation order', () async {
    await outbox.enqueue(testOp('second', createdAt: at(2)));
    await outbox.enqueue(
      testOp('first', createdAt: at(1), payload: {'liked': true}),
    );

    final first = await outbox.next(fixedNow);
    expect(first!.id, 'first');
    expect(first.uid, 'u1');
    expect(first.payload, {'liked': true});
    await outbox.remove('first');
    expect((await outbox.next(fixedNow))!.id, 'second');
  });

  test('reschedule applies exponential backoff capped at 5 minutes', () async {
    expect(PendingOp.backoff(1), const Duration(seconds: 2));
    expect(PendingOp.backoff(3), const Duration(seconds: 8));
    expect(PendingOp.backoff(40), const Duration(minutes: 5));

    await outbox.enqueue(testOp('a'));
    await outbox.reschedule('a', error: 'network', attempts: 3);

    expect(await outbox.next(fixedNow.add(const Duration(seconds: 7))), isNull);
    final op = await outbox.next(fixedNow.add(const Duration(seconds: 8)));
    expect(op!.attempts, 3);
    expect(op.lastError, 'network');
  });

  test('a delayed op holds back the following ones', () async {
    await outbox.enqueue(testOp('create', createdAt: at(1)));
    await outbox.enqueue(testOp('like', createdAt: at(2)));
    await outbox.reschedule('create', error: 'network', attempts: 1);

    expect(await outbox.next(fixedNow), isNull);
    await outbox.clearDelays();
    expect((await outbox.next(fixedNow))!.id, 'create');
  });

  test('a refused op is skipped until retry', () async {
    await outbox.enqueue(testOp('bad', createdAt: at(1)));
    await outbox.enqueue(testOp('good', createdAt: at(2)));
    await outbox.markFailed('bad', error: 'permission-denied');

    expect((await outbox.next(fixedNow))!.id, 'good');
    expect((await outbox.watchOps().first).first.hasFailed, isTrue);
    await outbox.retry('bad');
    expect((await outbox.next(fixedNow))!.id, 'bad');
  });

  test('only shows the ops of the signed-in user', () async {
    await outbox.enqueue(testOp('mine'));
    uid = 'u2';

    expect(await outbox.next(fixedNow), isNull);
    expect(await outbox.hasOpsFor('spot'), isFalse);
    expect(await outbox.watchOps().first, isEmpty);
    uid = 'u1';
    expect(await outbox.hasOpsFor('spot'), isTrue);
  });
}
