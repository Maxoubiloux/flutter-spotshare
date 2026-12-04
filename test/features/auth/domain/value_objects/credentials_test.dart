import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

void main() {
  group('Email', () {
    test('rejects malformed emails', () {
      for (final email in ['', 'plain', 'a@b', '@b.fr', 'a b@c.fr', 'a@b.']) {
        expect(Email.validate(email)?.message, 'email-invalid', reason: email);
      }
    });

    test('accepts a well-formed email, ignoring surrounding spaces', () {
      expect(Email.validate('alice@spotshare.app'), isNull);
      expect(Email.validate('  alice@spotshare.app '), isNull);
    });
  });

  group('Password', () {
    test('rejects passwords shorter than 8 characters', () {
      expect(Password.validate('1234567')?.message, 'password-too-short');
      expect(Password.validate('')?.field, 'password');
    });

    test('accepts a password of 8 characters', () {
      expect(Password.validate('12345678'), isNull);
    });
  });

  group('DisplayName', () {
    test('rejects names outside 2 to 40 characters once trimmed', () {
      for (final name in ['', ' a ', 'x' * 41]) {
        expect(DisplayName.validate(name)?.message, 'display-name-length');
      }
    });

    test('accepts names at the bounds', () {
      expect(DisplayName.validate('Al'), isNull);
      expect(DisplayName.validate('x' * 40), isNull);
    });
  });
}
