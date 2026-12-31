import 'dart:async';

import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/core/database/database_providers.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/network/connectivity_providers.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/media/domain/repositories/photo_upload_repository.dart';
import 'package:spotshare/features/media/presentation/media_providers.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/sync/data/image_precache_service.dart';
import 'package:spotshare/features/sync/domain/entities/sync_status.dart';
import 'package:spotshare/features/sync/presentation/sync_providers.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

class _MockMedia extends Mock implements MediaRepository {}

class _MockUploads extends Mock implements PhotoUploadRepository {}

class _MockPrecache extends Mock implements ImagePrecacheService {}

/// The demo scenario, with the real providers: only Firebase, the network
/// and the photo files are replaced.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const photo = LocalPhoto(path: '/tmp/photo.jpg', width: 0, height: 0);
  setUpAll(() => registerFallbackValue(photo));

  test('a spot created and liked offline is sent when the network '
      'returns', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final firestore = FakeFirebaseFirestore();
    final network = StreamController<bool>.broadcast();
    var online = false;
    final connectivity = MockConnectivityService();
    when(() => connectivity.isOnline).thenAnswer((_) async => online);
    when(() => connectivity.onlineChanges).thenAnswer((_) => network.stream);
    final media = _MockMedia();
    when(() => media.compress(any()))
        .thenAnswer((_) async => const Success(photo));
    when(() => media.thumbnail(any()))
        .thenAnswer((_) async => const Success(photo));
    when(() => media.deleteLocal(any())).thenAnswer((_) async {});
    final uploads = _MockUploads();
    when(
      () => uploads.upload(
        localPath: any(named: 'localPath'),
        storagePath: any(named: 'storagePath'),
      ),
    ).thenAnswer((_) => Stream.value(const UploadDone('https://x/p.jpg')));
    final precache = _MockPrecache();
    when(() => precache.precache(any())).thenAnswer((_) async {});

    final container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        firestoreProvider.overrideWithValue(firestore),
        connectivityServiceProvider.overrideWithValue(connectivity),
        mediaRepositoryProvider.overrideWithValue(media),
        photoUploadRepositoryProvider.overrideWithValue(uploads),
        imagePrecacheServiceProvider.overrideWithValue(precache),
        authStateProvider.overrideWithValue(const AsyncData(fakeUser)),
      ],
    )..listen(syncStarterProvider, (_, _) {});
    final statuses = <SyncStatus?>[];
    container.listen(
      syncStatusProvider,
      (_, status) => statuses.add(status.value),
    );

    // Airplane mode: create a spot, then like it.
    final created = await container.read(createSpotProvider)(validDraft);
    final spot = (created as Success<Spot>).value;
    await container.read(toggleLikeProvider)(spot: spot, liked: true);
    await pumpEventQueue();
    expect(statuses.last, const SyncStatus.pending(2));
    expect((await firestore.collection('spots').get()).docs, isEmpty);

    // The network is back: nothing else to do.
    online = true;
    network.add(true);
    for (var i = 0; i < 20 && statuses.last != const SyncIdle(); i++) {
      await pumpEventQueue();
    }

    expect(statuses.last, const SyncStatus.idle());
    final docs = (await firestore.collection('spots').get()).docs;
    expect(docs.single.id, spot.id);
    final like = await firestore.doc('spots/${spot.id}/likes/u1').get();
    expect(like.exists, isTrue);
    expect((await db.spotDao.getAll()).single.isPendingSync, isFalse);

    container.dispose();
    await network.close();
    await db.close();
  });
}
