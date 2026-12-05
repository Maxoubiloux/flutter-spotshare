// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

/// Signs in with email and password, after validating them.
class SignInWithEmail {
  const SignInWithEmail(this._repository);
  final AuthRepository _repository;

  Future<Result<AppUser>> call({
    required String email,
    required String password,
  }) async {
    // Invalid input never reaches Firebase (no useless network call).
    final failure = Email.validate(email) ?? Password.validate(password);
    if (failure != null) return Err(failure);
    return _repository.signInWithEmail(email: email.trim(), password: password);
  }
}
