// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';

/// Authentication contract, implemented in the data layer with Firebase.
///
/// Every method returns a [Result]: implementations never throw, they turn
/// Firebase exceptions into a [Failure].
abstract interface class AuthRepository {
  /// Current session, then every change: `null` when signed out.
  ///
  /// Firebase persists the session on the device, so the first event after
  /// a restart is the user who was signed in.
  Stream<AppUser?> authStateChanges();

  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Result<AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  /// Fails with `AuthFailure('cancelled')` when the user closes the Google
  /// account picker.
  Future<Result<AppUser>> signInWithGoogle();

  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<void>> signOut();
}
