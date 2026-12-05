// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

/// Ends the session. The router reacts to the session stream and sends the
/// user back to the login page: no navigation needed by the caller.
class SignOut {
  const SignOut(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.signOut();
}
