// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/failure.dart';

// Validation rules of the auth forms, as pure functions.
//
// Shared by the use cases **and** the form fields: the form shows the error
// live, the use case refuses invalid input even if the UI forgot a check.
// Each `validate` returns `null` when valid, otherwise a [ValidationFailure]
// whose message is mapped to an ARB key in `failure_l10n.dart`.

/// An email address. The check is deliberately loose (`x@y.z`): Firebase
/// does the real verification.
abstract final class Email {
  static final _pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static ValidationFailure? validate(String value) {
    if (!_pattern.hasMatch(value.trim())) {
      return const ValidationFailure('email-invalid', field: 'email');
    }
    return null;
  }
}

/// A password. Not trimmed: spaces are valid password characters.
abstract final class Password {
  static const minLength = 8;

  static ValidationFailure? validate(String value) {
    if (value.length < minLength) {
      return const ValidationFailure('password-too-short', field: 'password');
    }
    return null;
  }
}

/// The public name shown on spots and comments.
abstract final class DisplayName {
  static const minLength = 2;
  static const maxLength = 40;

  static ValidationFailure? validate(String value) {
    final length = value.trim().length;
    if (length < minLength || length > maxLength) {
      return const ValidationFailure(
        'display-name-length',
        field: 'displayName',
      );
    }
    return null;
  }
}
