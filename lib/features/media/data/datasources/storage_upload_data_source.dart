import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Thin wrapper around Firebase Storage uploads.
class StorageUploadDataSource {
  const StorageUploadDataSource(this._storage);

  final FirebaseStorage _storage;

  /// Starts the upload and returns its progress events. The last event has
  /// the `success` state; a failure is a `FirebaseException` stream error.
  Stream<TaskSnapshot> upload(String localPath, String storagePath) => _storage
      .ref(storagePath)
      .putFile(
        File(localPath),
        // Checked by storage.rules (images only).
        SettableMetadata(contentType: 'image/jpeg'),
      )
      .snapshotEvents;

  Future<String> downloadUrl(String storagePath) =>
      _storage.ref(storagePath).getDownloadURL();
}
