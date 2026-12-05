// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

/// Signs in with a Google account (OAuth). Nothing to validate: Google
/// collects the credentials in its own UI.
class SignInWithGoogle {
  const SignInWithGoogle(this._repository);
  final AuthRepository _repository;

  Future<Result<AppUser>> call() => _repository.signInWithGoogle();
}
