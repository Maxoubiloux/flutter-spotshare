import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/data/datasources/firebase_auth_data_source.dart';
import 'package:spotshare/features/auth/data/mappers/app_user_mapper.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

/// [AuthRepository] backed by Firebase Auth.
///
/// Its only job on top of the data source: map `User` to `AppUser` and turn
/// every exception into a domain [Failure].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  @override
  Stream<AppUser?> authStateChanges() =>
      _dataSource.authStateChanges().map((user) => user?.toAppUser());

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) => _guard(() async {
    final user = await _dataSource.signInWithEmail(email, password);
    return user.toAppUser();
  });

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) => _guard(() async {
    final user = await _dataSource.signUpWithEmail(
      email,
      password,
      displayName,
    );
    return user.toAppUser();
  });

  @override
  Future<Result<AppUser>> signInWithGoogle() => _guard(() async {
    final user = await _dataSource.signInWithGoogle();
    return user.toAppUser();
  });

  @override
  Future<Result<void>> sendPasswordReset(String email) =>
      _guard(() => _dataSource.sendPasswordReset(email));

  @override
  Future<Result<void>> signOut() => _guard(_dataSource.signOut);

  /// Runs [action] and converts any exception into an [Err].
  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on FirebaseAuthException catch (e) {
      return Err(mapAuthException(e));
    } on GoogleSignInException catch (e) {
      return Err(
        e.code == GoogleSignInExceptionCode.canceled
            ? const AuthFailure('cancelled')
            : const AuthFailure('google-failed'),
      );
    } on Exception catch (e) {
      return Err(UnknownFailure('unknown', e));
    }
  }
}

/// Maps a [FirebaseAuthException] code to a domain [Failure].
///
/// The [AuthFailure] message is the Firebase code, translated by the UI
/// (`failure_l10n.dart`); unknown codes get a generic message there.
Failure mapAuthException(FirebaseAuthException e) => switch (e.code) {
  'network-request-failed' => const NetworkFailure(),
  // Older SDKs and the emulator still return the two precise codes, which
  // Firebase replaced by `invalid-credential` (to avoid revealing whether
  // an account exists).
  'user-not-found' ||
  'wrong-password' => const AuthFailure('invalid-credential'),
  _ => AuthFailure(e.code),
};
