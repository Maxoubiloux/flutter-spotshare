import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Thin wrapper around the Firebase Auth and Google Sign-In SDKs.
///
/// It only calls the SDKs and lets their exceptions through:
/// `AuthRepositoryImpl` converts them into domain failures.
class FirebaseAuthDataSource {
  FirebaseAuthDataSource(this._auth, this._googleSignIn);

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  /// google_sign_in 7 must be initialised once before any other call.
  /// Kept as a Future so that concurrent callers share the same init.
  Future<void>? _googleInit;

  Future<void> _ensureGoogleInitialized() =>
      _googleInit ??= _googleSignIn.initialize();

  /// Firebase stores the session (a refresh token) on the device and
  /// renews the short-lived ID token by itself: this stream starts with
  /// the restored user after an app restart.
  ///
  /// `userChanges` rather than `authStateChanges`: it also emits when the
  /// user's profile changes, e.g. the display name saved right after an
  /// email sign-up. The profile (F11) needs that second event to store the
  /// real name.
  Stream<User?> authStateChanges() => _auth.userChanges();

  Future<User> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!;
  }

  Future<User> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    // The account exists and the user is signed in at this point: a failure
    // to store the name must not turn the sign-up into an error (the router
    // already opens the app). Best effort; the name can be edited in the
    // profile (F11).
    try {
      await user.updateDisplayName(displayName);
      // `reload` refreshes the local copy so that it includes the new name.
      await user.reload();
    } on Exception {
      return user;
    }
    return _auth.currentUser ?? user;
  }

  /// Opens the Google account picker, then exchanges the Google ID token
  /// for a Firebase session.
  Future<User> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    final account = await _googleSignIn.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    return result.user!;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() async {
    await _auth.signOut();
    // Also forget the Google account, so that the next Google sign-in shows
    // the account picker again. Best effort: a user who signed in by email
    // must be able to sign out even if Google Sign-In is not configured.
    try {
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();
    } on Exception {
      // Nothing to undo: the Firebase session is already closed.
    }
  }
}
