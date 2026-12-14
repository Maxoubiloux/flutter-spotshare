import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/data/datasources/avatar_storage_data_source.dart';
import 'package:spotshare/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:spotshare/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/profile/domain/usecases/change_avatar.dart';
import 'package:spotshare/features/profile/domain/usecases/ensure_profile.dart';
import 'package:spotshare/features/profile/domain/usecases/update_profile.dart';

// Dependency wiring of the profile feature. This is the only presentation
// file allowed to import `data/`: tests override `profileRepositoryProvider`.

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(
    ProfileRemoteDataSource(ref.watch(firestoreProvider)),
    AvatarStorageDataSource(ref.watch(firebaseStorageProvider)),
  ),
);

final ensureProfileProvider = Provider<EnsureProfile>(
  (ref) => EnsureProfile(ref.watch(profileRepositoryProvider)),
);

final updateProfileProvider = Provider<UpdateProfile>(
  (ref) => UpdateProfile(ref.watch(profileRepositoryProvider)),
);

final changeAvatarProvider = Provider<ChangeAvatar>(
  (ref) => ChangeAvatar(ref.watch(profileRepositoryProvider)),
);

/// Profile of the signed-in user, `null` when signed out (or while the
/// document is being created).
///
/// It watches [currentUserIdProvider]: when the user changes (sign-out,
/// other account), Riverpod rebuilds it and listens to the new document.
/// Not `autoDispose`: the profile tab and the header use it all the time.
final myProfileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(profileRepositoryProvider).watchProfile(uid);
});

/// Profile of any user (comments, ratings, spot author...).
final userProfileProvider = StreamProvider.autoDispose
    .family<UserProfile?, String>(
      (ref, uid) => ref.watch(profileRepositoryProvider).watchProfile(uid),
    );
