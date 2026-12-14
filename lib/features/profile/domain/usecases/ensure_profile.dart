// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';

/// Makes sure the signed-in [AppUser] has a `users/{uid}` document.
///
/// Created by the client (not by a Cloud Function): the rules only allow
/// a user to create their own document, without `spotsCount`.
class EnsureProfile {
  const EnsureProfile(this._repository);
  final ProfileRepository _repository;

  Future<Result<void>> call(AppUser user) => _repository.ensureProfile(user);
}
