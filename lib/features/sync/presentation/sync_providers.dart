import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/database/database_providers.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/network/connectivity_providers.dart';
import 'package:spotshare/core/utils/combine_streams.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/media/presentation/media_providers.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/sync/data/cache_purge_service.dart';
import 'package:spotshare/features/sync/data/handlers/add_comment_handler.dart';
import 'package:spotshare/features/sync/data/handlers/create_spot_handler.dart';
import 'package:spotshare/features/sync/data/handlers/rate_spot_handler.dart';
import 'package:spotshare/features/sync/data/handlers/spot_photo_uploader.dart';
import 'package:spotshare/features/sync/data/handlers/toggle_like_handler.dart';
import 'package:spotshare/features/sync/data/handlers/update_spot_handler.dart';
import 'package:spotshare/features/sync/data/image_precache_service.dart';
import 'package:spotshare/features/sync/data/offline_writer.dart';
import 'package:spotshare/features/sync/data/repositories/outbox_repository_impl.dart';
import 'package:spotshare/features/sync/data/sync_service.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';
import 'package:spotshare/features/sync/domain/entities/sync_status.dart';
import 'package:spotshare/features/sync/domain/repositories/outbox_repository.dart';
import 'package:spotshare/features/sync/domain/usecases/discard_op.dart';
import 'package:spotshare/features/sync/domain/usecases/retry_op.dart';

// Dependency wiring of the offline mode.

final outboxRepositoryProvider = Provider<OutboxRepository>(
  (ref) => OutboxRepositoryImpl(
    ref.watch(appDatabaseProvider).outboxDao,
    currentUid: () => ref.read(currentUserIdProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Not `autoDispose`: it works for the whole life of the app. Depends on the
/// data sources, not on the repositories, which themselves call it.
final syncServiceProvider = Provider<SyncService>((ref) {
  final remote = ref.watch(spotRemoteDataSourceProvider);
  final local = ref.watch(appDatabaseProvider).spotDao;
  final media = ref.watch(mediaRepositoryProvider);
  final photos = SpotPhotoUploader(
    ref.watch(preparePhotosForUploadProvider),
    ref.watch(photoUploadRepositoryProvider),
  );
  final service = SyncService(
    outbox: ref.watch(outboxRepositoryProvider),
    handlers: {
      PendingOpType.createSpot: CreateSpotHandler(remote, local, photos, media),
      PendingOpType.updateSpot: UpdateSpotHandler(remote, local, photos, media),
      PendingOpType.toggleLike: ToggleLikeHandler(
        ref.watch(likeRemoteDataSourceProvider),
      ),
      PendingOpType.addComment: AddCommentHandler(
        ref.watch(commentRemoteDataSourceProvider),
      ),
      PendingOpType.rateSpot: RateSpotHandler(
        ref.watch(ratingRemoteDataSourceProvider),
      ),
    },
    isOnline: () => ref.read(connectivityServiceProvider).isOnline,
    clock: ref.watch(clockProvider),
    currentUid: () => ref.read(currentUserIdProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Starts a synchronisation without waiting for it. Read at call time.
final requestSyncProvider = Provider<void Function()>(
  (ref) =>
      () => unawaited(ref.read(syncServiceProvider).syncNow()),
);

final offlineWriterProvider = Provider<OfflineWriter>((ref) {
  final uuid = ref.watch(uuidProvider);
  return OfflineWriter(
    outbox: ref.watch(outboxRepositoryProvider),
    isOnline: () => ref.read(connectivityServiceProvider).isOnline,
    requestSync: ref.watch(requestSyncProvider),
    newId: () => uuid.v4(),
    clock: ref.watch(clockProvider),
  );
});

final imagePrecacheServiceProvider = Provider<ImagePrecacheService>(
  (ref) => ImagePrecacheService(DefaultCacheManager()),
);

/// Everything that triggers the offline mode, started once in `app.dart`.
final syncStarterProvider = Provider<void>((ref) {
  final service = ref.watch(syncServiceProvider)
    ..start(ref.watch(connectivityServiceProvider).onlineChanges);
  final lifecycle = AppLifecycleListener(
    onResume: () => unawaited(service.retryNow()),
  );
  ref.onDispose(lifecycle.dispose);

  // At start (session restored) and at each sign-in: sends what this user
  // left in the queue, and cleans the cache.
  ref.listen(currentUserIdProvider, (_, uid) {
    if (uid == null) return;
    unawaited(service.syncNow());
    final purge = CachePurgeService(
      ref.read(appDatabaseProvider).spotDao,
      favoriteIds: () async {
        final favorites = await ref
            .read(likeRepositoryProvider)
            .watchFavorites(uid)
            .first
            .timeout(const Duration(seconds: 10));
        return {for (final favorite in favorites) favorite.spotId};
      },
      clock: ref.read(clockProvider),
    );
    unawaited(purge.purge());
  }, fireImmediately: true);
});

/// Actions of the signed-in user still in the queue, refused ones included.
final pendingOpsProvider = StreamProvider<List<PendingOp>>((ref) {
  // The queue is filtered by user: read it again when the user changes.
  ref.watch(currentUserIdProvider);
  return ref.watch(outboxRepositoryProvider).watchOps();
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  ref.watch(currentUserIdProvider);
  return combineStreams(
    ref.watch(outboxRepositoryProvider).watchOps(),
    ref.watch(syncServiceProvider).running,
    (ops, running) {
      final failed = ops.where((op) => op.hasFailed).length;
      if (running && ops.length > failed) return const SyncStatus.syncing();
      if (failed > 0) return SyncStatus.failed(failed);
      if (ops.isNotEmpty) return SyncStatus.pending(ops.length);
      return const SyncStatus.idle();
    },
  ).distinct();
});

final retryOpProvider = Provider<RetryOp>(
  (ref) => RetryOp(
    ref.watch(outboxRepositoryProvider),
    requestSync: ref.watch(requestSyncProvider),
  ),
);

final discardOpProvider = Provider<DiscardOp>(
  (ref) => DiscardOp(
    ref.watch(outboxRepositoryProvider),
    ref.watch(spotRepositoryProvider),
    ref.watch(mediaRepositoryProvider),
  ),
);
