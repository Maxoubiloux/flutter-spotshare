import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/network/connectivity_service.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  late MockConnectivity connectivity;
  late StreamController<List<ConnectivityResult>> changes;
  // What checkConnectivity() currently returns; tests mutate it.
  late List<ConnectivityResult> current;

  setUp(() {
    connectivity = MockConnectivity();
    // Broadcast: close() completes even if nothing ever listened.
    changes = StreamController<List<ConnectivityResult>>.broadcast();
    current = [ConnectivityResult.wifi];
    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => current);
    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => changes.stream);
  });

  tearDown(() => changes.close());

  test('isOnline is false when connectivity is none', () async {
    current = [ConnectivityResult.none];
    var probed = false;
    final service = ConnectivityService(
      connectivity: connectivity,
      probe: () async => probed = true,
    );

    expect(await service.isOnline, isFalse);
    expect(probed, isFalse, reason: 'no need to probe without a network');
  });

  test('isOnline is false when probe fails', () async {
    final service = ConnectivityService(
      connectivity: connectivity,
      probe: () async => false,
    );

    expect(await service.isOnline, isFalse);
  });

  test('isOnline is true when network is up and probe succeeds', () async {
    final service = ConnectivityService(
      connectivity: connectivity,
      probe: () async => true,
    );

    expect(await service.isOnline, isTrue);
  });

  test('onlineChanges emits distinct values', () async {
    final service = ConnectivityService(
      connectivity: connectivity,
      probe: () async => true,
    );
    final emitted = <bool>[];
    final sub = service.onlineChanges.listen(emitted.add);

    // Initial value: wifi -> true. Then wifi, none, none -> only one change.
    await pumpEventQueue();
    for (final next in [
      ConnectivityResult.wifi,
      ConnectivityResult.none,
      ConnectivityResult.none,
    ]) {
      current = [next];
      changes.add([next]);
      await pumpEventQueue();
    }
    await sub.cancel();

    expect(emitted, [true, false]);
  });
}
