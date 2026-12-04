import 'dart:convert';

import 'package:drift/drift.dart';

/// Stores a `List<String>` (tags, photo URLs, local paths) in a single TEXT
/// column as a JSON array, e.g. `["a","b"]`. SQLite has no array type, and
/// these lists are always read and written as a whole.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
