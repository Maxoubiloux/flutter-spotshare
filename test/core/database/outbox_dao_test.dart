import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/tables/pending_ops_table.dart';

PendingOpsTableCompanion _op(
  String id, {
  required DateTime createdAt,
  DateTime? nextAttemptAt,
}) {
  return PendingOpsTableCompanion.insert(
    id: id,
    type: PendingOpType.createSpot,
    entityId: 'spot-$id',
    payload: '{}',
    nextAttemptAt: Value(nextAttemptAt),
    createdAt: createdAt,
  );
}

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 6, 1, 12);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  group('nextBatch', () {
    test('nextBatch returns ops in creation order', () async {
      await db.outboxDao.enqueue(_op('b', createdAt: DateTime(2026, 6, 1, 10)));
      await db.outboxDao.enqueue(_op('a', createdAt: DateTime(2026, 6, 1, 9)));
      await db.outboxDao.enqueue(_op('c', createdAt: DateTime(2026, 6, 1, 11)));

      final batch = await db.outboxDao.nextBatch(now);

      expect(batch.map((o) => o.id), ['a', 'b', 'c']);
    });

    test('nextBatch skips ops scheduled in the future', () async {
      await db.outboxDao.enqueue(
        _op(
          'due',
          createdAt: DateTime(2026, 6, 1, 9),
          nextAttemptAt: now.subtract(const Duration(minutes: 1)),
        ),
      );
      await db.outboxDao.enqueue(
        _op(
          'later',
          createdAt: DateTime(2026, 6, 1, 10),
          nextAttemptAt: now.add(const Duration(minutes: 5)),
        ),
      );

      final batch = await db.outboxDao.nextBatch(now);

      expect(batch.map((o) => o.id), ['due']);
    });
  });

  group('watchPendingCount', () {
    test('watchPendingCount reflects enqueue and remove', () async {
      final counts = db.outboxDao.watchPendingCount();
      final expectation = expectLater(counts, emitsInOrder([0, 1, 0]));

      // Let the stream emit its initial value before writing.
      await pumpEventQueue();
      await db.outboxDao.enqueue(_op('a', createdAt: now));
      await pumpEventQueue();
      await db.outboxDao.remove('a');

      await expectation;
    });
  });
}
