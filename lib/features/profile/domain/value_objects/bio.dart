// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/failure.dart';

/// The short presentation text of a profile.
///
/// Shared by the use case and the form field, like `DisplayName` (F10).
/// Same limit as `firestore.rules`, so the server never refuses a bio that
/// the form accepted.
abstract final class Bio {
  static const maxLength = 280;

  static ValidationFailure? validate(String value) {
    if (value.trim().length > maxLength) {
      return const ValidationFailure('bio-too-long', field: 'bio');
    }
    return null;
  }
}
