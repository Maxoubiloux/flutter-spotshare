// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'outbox_dao.dart';

// ignore_for_file: type=lint
mixin _$OutboxDaoMixin on DatabaseAccessor<AppDatabase> {
  $PendingOpsTableTable get pendingOpsTable => attachedDatabase.pendingOpsTable;
  OutboxDaoManager get managers => OutboxDaoManager(this);
}

class OutboxDaoManager {
  final _$OutboxDaoMixin _db;
  OutboxDaoManager(this._db);
  $$PendingOpsTableTableTableManager get pendingOpsTable =>
      $$PendingOpsTableTableTableManager(
        _db.attachedDatabase,
        _db.pendingOpsTable,
      );
}
