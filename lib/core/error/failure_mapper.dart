import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:spotshare/core/error/failure.dart';

/// Maximum wait for one Firestore call. Offline, a Firestore write never
/// completes nor fails: without a limit, the caller would wait forever.
const networkTimeout = Duration(seconds: 20);

/// Translates any error of the data layer into a domain [Failure].
Failure failureFrom(Object error) => switch (error) {
  Failure() => error,
  TimeoutException() => const NetworkFailure(),
  FirebaseException(:final code) => switch (code) {
    'permission-denied' || 'unauthorized' => const PermissionFailure(),
    'unauthenticated' => const AuthFailure('signed-out'),
    'not-found' || 'object-not-found' => const NotFoundFailure(),
    'invalid-argument' => const ValidationFailure('invalid-argument'),
    'unavailable' ||
    'deadline-exceeded' ||
    'retry-limit-exceeded' => const NetworkFailure(),
    _ => UnknownFailure(code, error),
  },
  _ => UnknownFailure('unknown', error),
};
