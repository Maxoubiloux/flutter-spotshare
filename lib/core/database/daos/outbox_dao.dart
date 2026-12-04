import 'package:drift/drift.dart';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/tables/pending_ops_table.dart';

part 'outbox_dao.g.dart';

/// Queries on the `pending_ops` outbox.
@DriftAccessor(tables: [PendingOpsTable])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  OutboxDao(super.attachedDatabase);
}
