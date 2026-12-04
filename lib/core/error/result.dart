// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/failure.dart';

export 'package:spotshare/core/error/failure.dart';

/// Explicit outcome of an operation: either a [Success] or an [Err].
///
/// Consume it with an exhaustive `switch` or with [fold], never with a cast.
/// The failure variant is called `Err` (not `Error`) to avoid shadowing
/// `dart:core`'s `Error`.
sealed class Result<T> {
  const Result();

  R fold<R>(
    R Function(T value) onSuccess,
    R Function(Failure failure) onFailure,
  ) => switch (this) {
    Success(:final value) => onSuccess(value),
    Err(:final failure) => onFailure(failure),
  };
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Returns the value of a [Success], or throws the [Failure] of an [Err].
///
/// Meant for `AsyncNotifier.build()`: the thrown failure becomes the
/// `AsyncError` of the provider.
T unwrap<T>(Result<T> result) => switch (result) {
  Success(:final value) => value,
  Err(:final failure) => throw failure,
};
