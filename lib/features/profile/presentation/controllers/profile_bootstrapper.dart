import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/profile/presentation/profile_providers.dart';

/// Creates the `users/{uid}` document when a user signs in.
///
/// Not `autoDispose`: read once by `SpotShareApp`, it lives as long as the
/// app and reacts to every session change (email or Google sign-in,
/// restored session). `ensureProfile` does nothing if the profile exists.
final profileBootstrapperProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<AppUser?>>(authStateProvider, (previous, next) {
    final user = next.value;
    if (user == null) return;
    // The session stream also emits when the ID token is refreshed: only
    // a new user or a new name is worth a Firestore round trip.
    final before = previous?.value;
    if (user.uid == before?.uid && user.displayName == before?.displayName) {
      return;
    }
    // Fire and forget: on failure (offline...), the next session event or
    // the "Retry" button of the profile page tries again.
    unawaited(ref.read(ensureProfileProvider)(user));
  }, fireImmediately: true);
});
