// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

/// Display name written in `users/{uid}` when the profile is created.
///
/// Firestore rules require 2 to 40 characters, but Firebase Auth may not
/// know the name yet: after an email sign-up, the session starts *before*
/// the name is saved. We then use a [fallback] built from the email, and
/// replace it as soon as the real name arrives (see `ensureProfile`).
abstract final class InitialDisplayName {
  /// Used when nothing better is known.
  static const anonymous = 'SpotSharer';

  /// The part of the email before `@`, e.g. `alice` for `alice@mail.com`.
  static String fallback(AppUser user) {
    var name = user.email.split('@').first.trim();
    if (name.length > DisplayName.maxLength) {
      name = name.substring(0, DisplayName.maxLength);
    }
    return DisplayName.validate(name) == null ? name : anonymous;
  }

  /// The Firebase Auth name when it is valid, otherwise the [fallback].
  static String of(AppUser user) {
    final name = user.displayName?.trim() ?? '';
    return DisplayName.validate(name) == null ? name : fallback(user);
  }
}
