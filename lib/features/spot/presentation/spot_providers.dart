import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/database/database_providers.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/core/network/connectivity_providers.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/repositories/spot_repository_impl.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/create_spot.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_spot.dart';
import 'package:spotshare/features/spot/domain/usecases/update_spot.dart';
import 'package:spotshare/features/sync/presentation/sync_providers.dart';

final spotRemoteDataSourceProvider = Provider<SpotRemoteDataSource>(
  (ref) => SpotRemoteDataSource(ref.watch(firestoreProvider)),
);

/// The single place that picks the [SpotRepository] implementation:
/// Firestore kept in a Drift cache. `FakeSpotRepository` stays available
/// for tests and for a demo without Firebase (override this provider).
final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => SpotRepositoryImpl(
    remote: ref.watch(spotRemoteDataSourceProvider),
    local: ref.watch(appDatabaseProvider).spotDao,
    connectivity: ref.watch(connectivityServiceProvider),
    clock: ref.watch(clockProvider),
    uuid: ref.watch(uuidProvider),
    // `read` when writing: the repository is not rebuilt on sign-in.
    currentAuthor: () => ref.read(authStateProvider).value,
    outbox: ref.watch(outboxRepositoryProvider),
    requestSync: ref.watch(requestSyncProvider),
    onFeedRefreshed: (spots) =>
        unawaited(ref.read(imagePrecacheServiceProvider).precache(spots)),
  ),
);

final createSpotProvider = Provider<CreateSpot>(
  (ref) => CreateSpot(ref.watch(spotRepositoryProvider)),
);

final updateSpotProvider = Provider<UpdateSpot>(
  (ref) => UpdateSpot(ref.watch(spotRepositoryProvider)),
);

final deleteSpotProvider = Provider<DeleteSpot>(
  (ref) => DeleteSpot(ref.watch(spotRepositoryProvider)),
);

/// One spot, live. `null` once deleted.
final spotProvider = StreamProvider.autoDispose.family<Spot?, String>(
  (ref, id) => ref.watch(spotRepositoryProvider).watchSpot(id),
);

/// Spots created by a user (profile dashboard).
final spotsByAuthorProvider = StreamProvider.autoDispose
    .family<List<Spot>, String>(
      (ref, uid) => ref.watch(spotRepositoryProvider).watchByAuthor(uid),
    );
