import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Tells whether the device can actually reach our backend.
///
/// `connectivity_plus` only reports the *type* of network (wifi, mobile...).
/// Being on a wifi without Internet (captive portal, router down) still
/// reports `wifi`, so we confirm with a real reachability [probe].
class ConnectivityService {
  ConnectivityService({
    Connectivity? connectivity,
    Future<bool> Function()? probe,
  }) : _connectivity = connectivity ?? Connectivity(),
       _probe = probe ?? _dnsProbe;

  final Connectivity _connectivity;
  final Future<bool> Function() _probe;

  /// True when a network interface is up AND the probe succeeds.
  Future<bool> get isOnline async {
    final results = await _connectivity.checkConnectivity();
    final hasNetwork = results.any((r) => r != ConnectivityResult.none);
    if (!hasNetwork) return false;
    return _probe();
  }

  /// Current status first, then one value per real change (no duplicates).
  Stream<bool> get onlineChanges => _statusStream().distinct();

  Stream<bool> _statusStream() async* {
    yield await isOnline;
    yield* _connectivity.onConnectivityChanged.asyncMap((_) => isOnline);
  }

  /// Resolves the Firestore host: cheap, and proves DNS + routing work.
  static Future<bool> _dnsProbe() async {
    try {
      final addresses = await InternetAddress.lookup('firestore.googleapis.com')
          .timeout(const Duration(seconds: 3));
      return addresses.isNotEmpty && addresses.first.rawAddress.isNotEmpty;
    } on Exception {
      // SocketException, TimeoutException or anything else the lookup throws:
      // the backend is not reachable, which is an answer, not an error.
      return false;
    }
  }
}
