import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:spotshare/core/database/converters.dart';
import 'package:spotshare/core/database/daos/outbox_dao.dart';
import 'package:spotshare/core/database/daos/spot_dao.dart';
import 'package:spotshare/core/database/tables/pending_ops_table.dart';
import 'package:spotshare/core/database/tables/spots_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [SpotsTable, PendingOpsTable],
  daos: [SpotDao, OutboxDao],
)
class AppDatabase extends _$AppDatabase {
  /// Without argument, opens the `spotshare` SQLite file on the device.
  /// Tests pass `NativeDatabase.memory()` to get a fresh in-memory database.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'spotshare'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // v1: nothing to migrate yet.
      // When a table changes: run /gen, bump schemaVersion, then add one
      // step per version here, e.g.
      // if (from < 2) await m.addColumn(spotsTable, spotsTable.newColumn);
    },
  );
}
