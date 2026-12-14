// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';

/// Uploads a new avatar, then stores its URL in the profile.
///
/// The profile is only updated once the file is online: it never points
/// to an image that failed to upload.
class ChangeAvatar {
  const ChangeAvatar(this._repository);
  final ProfileRepository _repository;

  /// Returns the URL of the new avatar.
  Future<Result<String>> call({
    required String uid,
    required String localPath,
  }) async {
    final upload = await _repository.uploadAvatar(uid, localPath);
    if (upload case Success(value: final url)) {
      final saved = await _repository.updateProfile(uid, avatarUrl: url);
      return switch (saved) {
        Success() => Success(url),
        Err(:final failure) => Err(failure),
      };
    }
    return upload;
  }
}
