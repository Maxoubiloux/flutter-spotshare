import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

/// Firestore `Timestamp` <-> Dart `DateTime`.
///
/// A document written with `FieldValue.serverTimestamp()` is first seen
/// locally with a `null` date (the server has not set it yet): we then use
/// the current time, replaced by the real value on the next snapshot.
class TimestampConverter implements JsonConverter<DateTime, Object?> {
  const TimestampConverter();

  @override
  DateTime fromJson(Object? json) => switch (json) {
    Timestamp() => json.toDate(),
    DateTime() => json,
    _ => DateTime.now(),
  };

  @override
  Object toJson(DateTime date) => Timestamp.fromDate(date);
}

/// Firestore stores `GeoPoint` natively: the value is passed through as is.
/// The converter only tells json_serializable how to type it.
class GeoPointConverter implements JsonConverter<GeoPoint, Object?> {
  const GeoPointConverter();

  @override
  GeoPoint fromJson(Object? json) => json! as GeoPoint;

  @override
  Object toJson(GeoPoint point) => point;
}
