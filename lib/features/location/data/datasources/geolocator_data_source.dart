import 'package:geolocator/geolocator.dart';

/// Thin wrapper around the static `Geolocator` API, so that the repository
/// can be tested with a mock instead of the real GPS.
class GeolocatorDataSource {
  const GeolocatorDataSource();

  /// Maximum wait for a GPS fix before falling back to the last known one.
  static const timeLimit = Duration(seconds: 10);

  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<LocationPermission> checkPermission() => Geolocator.checkPermission();

  /// Shows the system permission dialog.
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  /// Throws a `TimeoutException` after [timeLimit].
  Future<Position> currentPosition() => Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: timeLimit,
    ),
  );

  /// Position cached by the OS (may be old), or `null`.
  Future<Position?> lastKnownPosition() => Geolocator.getLastKnownPosition();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
