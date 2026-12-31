import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/tables/pending_ops_table.dart';

PendingOpsTableCompanion _op(String id, {required DateTime createdAt}) =>
    PendingOpsTableCompanion.insert(
      id: id,
      type: PendingOpType.createSpot,
      entityId: 'spot-$id',
      payload: '{}',
      createdAt: createdAt,
    );

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 6, 1, 12);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('getAll returns ops in creation order', () async {
    await db.outboxDao.enqueue(_op('b', createdAt: DateTime(2026, 6, 1, 10)));
    await db.outboxDao.enqueue(_op('a', createdAt: DateTime(2026, 6, 1, 9)));
    await db.outboxDao.enqueue(_op('c', createdAt: DateTime(2026, 6, 1, 11)));

    final ops = await db.outboxDao.getAll();
    expect(ops.map((o) => o.id), ['a', 'b', 'c']);
  });

  test('ops of the same second keep the insertion order', () async {
    for (final (index, id) in ['z', 'm', 'a'].indexed) {
      await db.outboxDao.enqueue(
        // Milliseconds are lost in the database.
        _op(id, createdAt: now.add(Duration(milliseconds: 900 - index))),
      );
    }
    final ops = await db.outboxDao.getAll();
    expect(ops.map((o) => o.id), ['z', 'm', 'a']);
  });

  test('watchAll reflects enqueue and remove', () async {
    final counts = db.outboxDao.watchAll().map((ops) => ops.length);
    final expectation = expectLater(counts, emitsInOrder([0, 1, 0]));

    // Let the stream emit its initial value before writing.
    await pumpEventQueue();
    await db.outboxDao.enqueue(_op('a', createdAt: now));
    await pumpEventQueue();
    await db.outboxDao.remove('a');

    await expectation;
  });

  test('clearDelays makes every op ready', () async {
    await db.outboxDao.enqueue(_op('a', createdAt: now));
    await db.outboxDao.setAttempt('a', attempts: 2, nextAttemptAt: now);
    await db.outboxDao.clearDelays();

    final op = (await db.outboxDao.getAll()).single;
    expect(op.nextAttemptAt, isNull);
    expect(op.attempts, 2);
  });
}
