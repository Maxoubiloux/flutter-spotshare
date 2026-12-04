import 'dart:async';
import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Thin wrapper around Firebase Storage uploads.
class StorageUploadDataSource {
  const StorageUploadDataSource(this._storage);

  final FirebaseStorage _storage;

  /// Upper bound for fetching the download URL once the file is sent.
  static const urlTimeout = Duration(seconds: 30);

  /// Starts the upload when listened to and returns its progress events.
  /// The last event has the `success` state; a failure is a
  /// `FirebaseException` stream error.
  ///
  /// Cancelling the subscription (screen closed) also cancels the upload,
  /// so no transfer keeps running for nothing.
  Stream<TaskSnapshot> upload(String localPath, String storagePath) {
    UploadTask? task;
    StreamSubscription<TaskSnapshot>? subscription;
    late final StreamController<TaskSnapshot> controller;
    controller = StreamController<TaskSnapshot>(
      onListen: () {
        task = _storage
            .ref(storagePath)
            .putFile(
              File(localPath),
              // Checked by storage.rules (images only).
              SettableMetadata(contentType: 'image/jpeg'),
            );
        subscription = task!.snapshotEvents.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
      },
      onCancel: () async {
        await subscription?.cancel();
        final state = task?.snapshot.state;
        if (state == TaskState.running || state == TaskState.paused) {
          await task?.cancel();
        }
      },
    );
    return controller.stream;
  }

  /// Throws a `TimeoutException` after [urlTimeout].
  Future<String> downloadUrl(String storagePath) =>
      _storage.ref(storagePath).getDownloadURL().timeout(urlTimeout);
}
