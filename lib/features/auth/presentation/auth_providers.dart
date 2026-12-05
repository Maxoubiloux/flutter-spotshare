import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:spotshare/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/auth/domain/usecases/send_password_reset.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_out.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_up_with_email.dart';

// Dependency wiring of the auth feature. This is the only presentation file
// allowed to import `data/`: tests override `authRepositoryProvider`.

final googleSignInProvider = Provider<GoogleSignIn>(
  (ref) => GoogleSignIn.instance,
);

final firebaseAuthDataSourceProvider = Provider<FirebaseAuthDataSource>(
  (ref) => FirebaseAuthDataSource(
    ref.watch(firebaseAuthProvider),
    ref.watch(googleSignInProvider),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(ref.watch(firebaseAuthDataSourceProvider)),
);

final signInWithEmailProvider = Provider<SignInWithEmail>(
  (ref) => SignInWithEmail(ref.watch(authRepositoryProvider)),
);

final signUpWithEmailProvider = Provider<SignUpWithEmail>(
  (ref) => SignUpWithEmail(ref.watch(authRepositoryProvider)),
);

final signInWithGoogleProvider = Provider<SignInWithGoogle>(
  (ref) => SignInWithGoogle(ref.watch(authRepositoryProvider)),
);

final sendPasswordResetProvider = Provider<SendPasswordReset>(
  (ref) => SendPasswordReset(ref.watch(authRepositoryProvider)),
);

/// Sign-out action, used by the profile page button (F11).
final signOutProvider = Provider<SignOut>(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);

/// Current session: `null` when signed out.
///
/// Global state, hence no `autoDispose`. The router listens to it (see
/// `RouterRefresh`) to send a signed-out user back to the login page.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Uid of the signed-in user, or `null` (signed out, loading or error).
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider).value?.uid,
);
