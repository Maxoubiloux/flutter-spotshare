// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/geo.dart';

/// The device position (GPS), behind an interface so that it can be mocked.
abstract interface class LocationRepository {
  /// Asks for the permission if needed.
  ///
  /// Errors: `PermissionFailure('location-denied')`,
  /// `PermissionFailure('location-disabled')`, `NetworkFailure` (timeout).
  Future<Result<GeoPosition>> currentPosition();

  /// Opens the app settings, so that a user who refused the permission for
  /// good can grant it. `false` when the settings could not be opened.
  Future<bool> openAppSettings();
}
