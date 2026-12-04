import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:spotshare/core/database/app_database.dart';

/// Single database connection for the whole app (not autoDispose: opening
/// SQLite is costly and Drift streams must share the same instance).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
