// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

/// Creates an account, after validating the three fields.
class SignUpWithEmail {
  const SignUpWithEmail(this._repository);
  final AuthRepository _repository;

  Future<Result<AppUser>> call({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final failure =
        DisplayName.validate(displayName) ??
        Email.validate(email) ??
        Password.validate(password);
    if (failure != null) return Err(failure);
    return _repository.signUpWithEmail(
      email: email.trim(),
      password: password,
      displayName: displayName.trim(),
    );
  }
}
