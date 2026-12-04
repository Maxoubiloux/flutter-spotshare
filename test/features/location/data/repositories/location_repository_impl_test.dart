import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/data/datasources/geolocator_data_source.dart';
import 'package:spotshare/features/location/data/repositories/location_repository_impl.dart';

class _MockDataSource extends Mock implements GeolocatorDataSource {}

Position _position(double lat, double lng) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: DateTime.utc(2026),
  accuracy: 5,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

void main() {
  late _MockDataSource dataSource;
  late LocationRepositoryImpl repository;

  setUp(() {
    dataSource = _MockDataSource();
    repository = LocationRepositoryImpl(dataSource);
    when(dataSource.isServiceEnabled).thenAnswer((_) async => true);
    when(dataSource.checkPermission)
        .thenAnswer((_) async => LocationPermission.whileInUse);
  });

  Future<Failure> failure() async =>
      ((await repository.currentPosition()) as Err).failure;

  test('maps denied permission to PermissionFailure', () async {
    when(dataSource.checkPermission)
        .thenAnswer((_) async => LocationPermission.denied);
    when(dataSource.requestPermission)
        .thenAnswer((_) async => LocationPermission.denied);

    final result = await failure();

    expect(result, isA<PermissionFailure>());
    expect(result.message, 'location-denied');
    verify(dataSource.requestPermission).called(1);
  });

  test('does not ask again when denied forever', () async {
    when(dataSource.checkPermission)
        .thenAnswer((_) async => LocationPermission.deniedForever);

    expect((await failure()).message, 'location-denied');
    verifyNever(dataSource.requestPermission);
  });

  test('reports a disabled location service', () async {
    when(dataSource.isServiceEnabled).thenAnswer((_) async => false);

    expect((await failure()).message, 'location-disabled');
  });

  test('returns position when granted', () async {
    when(dataSource.currentPosition)
        .thenAnswer((_) async => _position(48.85, 2.35));

    final result = await repository.currentPosition();

    expect(
      (result as Success<GeoPosition>).value,
      const GeoPosition(48.85, 2.35),
    );
  });

  test('falls back to the last known position on timeout', () async {
    when(dataSource.currentPosition).thenThrow(TimeoutException('gps'));
    when(dataSource.lastKnownPosition)
        .thenAnswer((_) async => _position(45.76, 4.83));

    final result = await repository.currentPosition();

    expect(
      (result as Success<GeoPosition>).value,
      const GeoPosition(45.76, 4.83),
    );
  });

  test('fails with NetworkFailure on timeout without known position', () async {
    when(dataSource.currentPosition).thenThrow(TimeoutException('gps'));
    when(dataSource.lastKnownPosition).thenAnswer((_) async => null);

    expect(await failure(), isA<NetworkFailure>());
  });

  test('fails cleanly when the last known position throws', () async {
    when(dataSource.currentPosition).thenThrow(TimeoutException('gps'));
    when(dataSource.lastKnownPosition).thenThrow(Exception('platform'));

    expect(await failure(), isA<NetworkFailure>());
  });
}
