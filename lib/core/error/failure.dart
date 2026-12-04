// Pure Dart: usable from the domain layer.

/// Business errors exposed by the domain.
///
/// Firebase / platform exceptions never leave the data layer: repositories
/// translate them into one of these subclasses. `Failure` implements
/// [Exception] so that `unwrap` can throw it inside an `AsyncNotifier`
/// (Riverpod then exposes it as `AsyncError`).
sealed class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'network']);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'permission-denied']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'not-found']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.field});

  /// Name of the invalid form field, if any.
  final String? field;
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'unknown', this.cause]);

  /// Original error, kept for logging.
  final Object? cause;
}
