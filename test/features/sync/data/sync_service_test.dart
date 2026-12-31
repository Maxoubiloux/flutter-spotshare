import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';
import 'package:spotshare/features/sync/data/sync_service.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/sync_helpers.dart';

/// In-memory queue: Drift does not run under `fakeAsync`.
class _MemoryOutbox implements OutboxRepository {
  final ops = <PendingOp>[];
  final delayed = <String>{};

  @override
  Future<PendingOp?> next(DateTime now) async {
    final op = ops.where((op) => !op.hasFailed).firstOrNull;
    return delayed.contains(op?.id) ? null : op;
  }

  void _setAttempts(String id, int attempts) {
    final index = ops.indexWhere((op) => op.id == id);
    ops[index] = ops[index].copyWith(attempts: attempts);
  }

  @override
  Future<void> remove(String id) async => ops.removeWhere((o) => o.id == id);

  @override
  Future<void> reschedule(
    String id, {
    required String error,
    required int attempts,
  }) async {
    _setAttempts(id, attempts);
    delayed.add(id);
    Timer(PendingOp.backoff(attempts), () => delayed.remove(id));
  }

  @override
  Future<void> markFailed(String id, {required String error}) async =>
      _setAttempts(id, PendingOp.failedForGood);

  @override
  Future<void> clearDelays() async => delayed.clear();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHandler implements OpHandler {
  final calls = <String>[];
  Object? Function(PendingOp op) error = (_) => null;
  Completer<void>? gate;

  @override
  Future<void> run(PendingOp op) async {
    calls.add(op.id);
    await gate?.future;
    final failure = error(op);
    if (failure != null) throw failure;
  }
}

void main() {
  late _MemoryOutbox outbox;
  late _FakeHandler handler;
  late StreamController<bool> network;
  late bool online;
  String? uid;

  setUp(() {
    outbox = _MemoryOutbox();
    handler = _FakeHandler();
    // Broadcast: can be closed without having been listened to.
    network = StreamController<bool>.broadcast();
    online = true;
    uid = 'u1';
  });
  tearDown(() => network.close());

  SyncService service() => SyncService(
    outbox: outbox,
    handlers: {for (final type in PendingOpType.values) type: handler},
    isOnline: () async => online,
    clock: () => fixedNow,
    currentUid: () => uid,
  );

  test('runs when network comes back', () {
    fakeAsync((async) {
      online = false;
      outbox.ops.add(testOp('a'));
      final sync = service()..start(network.stream);
      network.add(false);
      async.flushMicrotasks();
      expect(handler.calls, isEmpty);

      online = true;
      network.add(true);
      async.flushMicrotasks();
      expect(handler.calls, ['a']);
      expect(outbox.ops, isEmpty);
      unawaited(sync.dispose());
    });
  });

  test('processes ops in order and stops on network failure', () {
    fakeAsync((async) {
      outbox.ops.addAll([testOp('a'), testOp('b'), testOp('c')]);
      handler.error = (op) => op.id == 'b' ? const NetworkFailure() : null;
      final sync = service();
      unawaited(sync.syncNow());
      async.flushMicrotasks();

      expect(handler.calls, ['a', 'b']);
      expect(outbox.ops.map((op) => op.id), ['b', 'c']);
      expect(outbox.ops.first.attempts, 1);

      // Tries again by itself after the delay.
      handler.error = (_) => null;
      async.elapse(const Duration(seconds: 2));
      expect(handler.calls, ['a', 'b', 'b', 'c']);
      expect(outbox.ops, isEmpty);
      unawaited(sync.dispose());
    });
  });

  test('does not run twice concurrently', () {
    fakeAsync((async) {
      outbox.ops.add(testOp('a'));
      handler.gate = Completer<void>();
      final sync = service();
      unawaited(sync.syncNow());
      unawaited(sync.syncNow());
      async.flushMicrotasks();
      expect(handler.calls, ['a']);

      // Queued during the run: sent in the same run.
      outbox.ops.add(testOp('b'));
      handler.gate!.complete();
      async.flushMicrotasks();
      expect(handler.calls, ['a', 'b']);
      unawaited(sync.dispose());
    });
  });

  test('marks permission errors as failed', () async {
    outbox.ops.addAll([testOp('a'), testOp('b')]);
    handler.error = (op) => op.id == 'a'
        ? FirebaseException(plugin: 'firestore', code: 'permission-denied')
        : null;
    final sync = service();
    await sync.syncNow();

    // The refused op stays, the following one is sent.
    expect(outbox.ops.single.id, 'a');
    expect(outbox.ops.single.hasFailed, isTrue);
    await sync.dispose();
  });

  test('gives up on an unknown error after several tries', () {
    fakeAsync((async) {
      outbox.ops.add(testOp('a'));
      handler.error = (_) => Exception('boom');
      final sync = service();
      unawaited(sync.syncNow());
      async.elapse(const Duration(minutes: 5));

      expect(handler.calls, hasLength(SyncService.maxUnknownAttempts));
      expect(outbox.ops.single.hasFailed, isTrue);
      unawaited(sync.dispose());
    });
  });

  test('checks again when the network returns without any event', () {
    fakeAsync((async) {
      online = false;
      outbox.ops.add(testOp('a'));
      final sync = service();
      unawaited(sync.syncNow());
      async.flushMicrotasks();
      online = true;
      async.elapse(SyncService.offlineCheck);
      expect(handler.calls, ['a']);
      unawaited(sync.dispose());
    });
  });

  test('stops when the user signs out during a run', () async {
    outbox.ops.addAll([testOp('a'), testOp('b')]);
    handler.error = (_) {
      uid = null;
      return null;
    };
    final sync = service();
    await sync.syncNow();
    expect(handler.calls, ['a']);
    await sync.dispose();
  });

  test('running tells when a synchronisation is in progress', () async {
    outbox.ops.add(testOp('a'));
    final sync = service();
    final events = <bool>[];
    final sub = sync.running.listen(events.add);
    await pumpEventQueue();
    await sync.syncNow();
    await pumpEventQueue();
    expect(events, [false, true, false]);
    await sub.cancel();
    await sync.dispose();
  });
}
