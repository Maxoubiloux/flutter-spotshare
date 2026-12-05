// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/failure.dart';

/// Sends local photos to the cloud storage.
abstract interface class PhotoUploadRepository {
  /// Uploads [localPath] to [storagePath] (e.g. `spots/<uid>/<spotId>/0.jpg`)
  /// as `image/jpeg`. Emits progress, then [UploadDone] with the download
  /// URL, or [UploadFailed]. The stream never emits an error event.
  Stream<UploadProgress> upload({
    required String localPath,
    required String storagePath,
  });
}

/// Progress of one upload, consumed with an exhaustive `switch`.
sealed class UploadProgress {
  const UploadProgress();
}

final class UploadRunning extends UploadProgress {
  const UploadRunning(this.fraction);

  /// Between 0 and 1.
  final double fraction;
}

final class UploadDone extends UploadProgress {
  const UploadDone(this.url);
  final String url;
}

final class UploadFailed extends UploadProgress {
  const UploadFailed(this.failure);
  final Failure failure;
}
