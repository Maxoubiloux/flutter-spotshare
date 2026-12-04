import 'package:drift/drift.dart';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/tables/spots_table.dart';

part 'spot_dao.g.dart';

/// Queries on the local `spots` table.
@DriftAccessor(tables: [SpotsTable])
class SpotDao extends DatabaseAccessor<AppDatabase> with _$SpotDaoMixin {
  SpotDao(super.attachedDatabase);
}
