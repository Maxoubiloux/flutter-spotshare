import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';
import 'package:spotshare/features/location/data/datasources/geolocator_data_source.dart';
import 'package:spotshare/features/location/domain/repositories/location_repository.dart';

/// [LocationRepository] backed by the `geolocator` plugin.
class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl(this._dataSource);

  final GeolocatorDataSource _dataSource;

  static const _disabled = PermissionFailure('location-disabled');
  static const _denied = PermissionFailure('location-denied');

  @override
  Future<Result<GeoPosition>> currentPosition() async {
    try {
      // 1. Location turned off in the device settings.
      if (!await _dataSource.isServiceEnabled()) return const Err(_disabled);

      // 2. Permission: asked once; "denied forever" can only be changed in
      //    the app settings (see openAppSettings).
      var permission = await _dataSource.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _dataSource.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const Err(_denied);
      }

      // 3. A fresh fix, or the last known one if the GPS is too slow
      //    (indoors, for example).
      return Success(_toGeo(await _dataSource.currentPosition()));
    } on TimeoutException {
      return _lastKnownOr(const NetworkFailure('location-timeout'));
    } on LocationServiceDisabledException {
      return const Err(_disabled);
    } on PermissionDeniedException {
      return const Err(_denied);
    } on Exception catch (e) {
      return Err(UnknownFailure('location', e));
    }
  }

  @override
  Future<bool> openAppSettings() => _dataSource.openAppSettings();

  /// Called from a `catch`: must not throw itself.
  Future<Result<GeoPosition>> _lastKnownOr(Failure failure) async {
    try {
      final last = await _dataSource.lastKnownPosition();
      return last == null ? Err(failure) : Success(_toGeo(last));
    } on Exception {
      return Err(failure);
    }
  }

  static GeoPosition _toGeo(Position p) => GeoPosition(p.latitude, p.longitude);
}
