import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Uploads avatars to Firebase Storage, at `avatars/{uid}/avatar.jpg`.
///
/// One file per user: a new avatar replaces the previous one, so old
/// photos do not pile up in Storage.
class AvatarStorageDataSource {
  const AvatarStorageDataSource(this._storage);

  final FirebaseStorage _storage;

  static const urlTimeout = Duration(seconds: 30);

  /// Returns the download URL. Throws `FirebaseException` on failure and
  /// `TimeoutException` if the URL takes longer than [urlTimeout].
  Future<String> upload(String uid, String localPath) async {
    final ref = _storage.ref('avatars/$uid/avatar.jpg');
    await ref.putFile(
      File(localPath),
      // Checked by storage.rules (images only, < 2 MB).
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL().timeout(urlTimeout);
  }
}
