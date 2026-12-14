import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/features/profile/data/dtos/user_profile_dto.dart';

/// Thin wrapper around the `users` collection.
class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  /// `null` while the document does not exist.
  Stream<UserProfileDto?> watchProfile(String uid) {
    return _user(uid).snapshots().map(
      (snapshot) =>
          snapshot.exists ? UserProfileDto.fromFirestore(snapshot) : null,
    );
  }

  /// Creates the document with [newProfile] if it is missing.
  ///
  /// If it exists but still holds the temporary [fallbackName] (written
  /// before Firebase Auth knew the real name), the name is replaced by the
  /// one of [newProfile]. Anything else is left untouched.
  ///
  /// A transaction makes "read, then create" atomic: two calls at the same
  /// time cannot both create the document.
  Future<void> ensureProfile(
    UserProfileDto newProfile, {
    required String fallbackName,
  }) {
    final ref = _user(newProfile.uid);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) {
        transaction.set(ref, newProfile.toCreateMap());
        return;
      }
      final storedName = snapshot.data()?['displayName'];
      if (storedName == fallbackName &&
          newProfile.displayName != fallbackName) {
        transaction.update(ref, {'displayName': newProfile.displayName});
      }
    });
  }

  Future<void> updateProfile(String uid, Map<String, Object?> fields) {
    return _user(uid).update(fields);
  }
}
