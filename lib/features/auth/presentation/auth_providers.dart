import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';

/// Current session: `null` when signed out.
///
/// Global state, hence no `autoDispose`.
/// STUB: always signed in as a dev user. F10 replaces the body with the
/// Firebase Auth stream.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) =>
      Stream.value(const AppUser(uid: 'dev-user', email: 'dev@spotshare.app')),
);

/// Uid of the signed-in user, or `null` (signed out, loading or error).
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider).value?.uid,
);
