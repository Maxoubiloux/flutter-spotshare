// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spot_dao.dart';

// ignore_for_file: type=lint
mixin _$SpotDaoMixin on DatabaseAccessor<AppDatabase> {
  $SpotsTableTable get spotsTable => attachedDatabase.spotsTable;
  SpotDaoManager get managers => SpotDaoManager(this);
}

class SpotDaoManager {
  final _$SpotDaoMixin _db;
  SpotDaoManager(this._db);
  $$SpotsTableTableTableManager get spotsTable =>
      $$SpotsTableTableTableManager(_db.attachedDatabase, _db.spotsTable);
}
