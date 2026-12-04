import 'package:drift/drift.dart';

import 'package:spotshare/core/database/converters.dart';

/// Local copy of the spots shown in the app. The UI always reads this table
/// (single source of truth); Firestore only refreshes it when online.
@DataClassName('SpotRow')
class SpotsTable extends Table {
  @override
  String get tableName => 'spots';

  /// Client-generated uuid, identical to the Firestore document id.
  TextColumn get id => text()();
  TextColumn get authorId => text()();
  TextColumn get authorName => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  TextColumn get tags => text().map(const StringListConverter())();
  TextColumn get address => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  TextColumn get geohash => text()();
  TextColumn get photoUrls => text().map(const StringListConverter())();

  /// Photos captured offline and not uploaded yet (files in app documents).
  TextColumn get localPhotoPaths => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
  TextColumn get thumbUrl => text().nullable()();
  TextColumn get videoUrl => text().nullable()();
  RealColumn get ratingAvg => real().withDefault(const Constant(0))();
  IntColumn get ratingCount => integer().withDefault(const Constant(0))();
  IntColumn get likesCount => integer().withDefault(const Constant(0))();
  IntColumn get commentsCount => integer().withDefault(const Constant(0))();

  /// True while a local write of this spot waits in the outbox. Such a row is
  /// never overwritten by a server refresh (see `SpotDao.upsertAll`).
  BoolColumn get isPendingSync =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Last time this row was written locally; used to purge old cache.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
