import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/features/spot/data/repositories/fake_spot_repository.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

/// The single place that picks the [SpotRepository] implementation.
///
/// TEMPORARY: in-memory fake. F13 replaces only this body with the
/// Firestore + Drift repository; no screen has to change.
final spotRepositoryProvider = Provider<SpotRepository>((ref) {
  final repository = FakeSpotRepository(
    uuid: ref.watch(uuidProvider),
    clock: ref.watch(clockProvider),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

/// One spot, live. `null` once deleted.
final spotProvider = StreamProvider.autoDispose.family<Spot?, String>(
  (ref, id) => ref.watch(spotRepositoryProvider).watchSpot(id),
);

/// Spots created by a user (profile dashboard).
final spotsByAuthorProvider = StreamProvider.autoDispose
    .family<List<Spot>, String>(
      (ref, uid) => ref.watch(spotRepositoryProvider).watchByAuthor(uid),
    );
