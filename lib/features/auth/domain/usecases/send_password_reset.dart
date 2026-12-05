// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

/// Sends a password reset email, after validating the address.
class SendPasswordReset {
  const SendPasswordReset(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(String email) async {
    final failure = Email.validate(email);
    if (failure != null) return Err(failure);
    return _repository.sendPasswordReset(email.trim());
  }
}
