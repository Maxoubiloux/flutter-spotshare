import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/profile/domain/value_objects/bio.dart';
import 'package:spotshare/features/profile/domain/value_objects/initial_display_name.dart';

void main() {
  group('Bio', () {
    test('accepts an empty bio and 280 characters', () {
      expect(Bio.validate(''), isNull);
      expect(Bio.validate('a' * 280), isNull);
    });

    test('rejects 281 characters', () {
      expect(Bio.validate('a' * 281)?.message, 'bio-too-long');
    });
  });

  group('InitialDisplayName', () {
    test('uses the Firebase Auth name when it is valid', () {
      const user = AppUser(uid: 'u1', email: 'a@b.c', displayName: ' Alice ');
      expect(InitialDisplayName.of(user), 'Alice');
    });

    test('falls back to the email before @ when there is no name', () {
      const user = AppUser(uid: 'u1', email: 'alice.martin@mail.com');
      expect(InitialDisplayName.of(user), 'alice.martin');
    });

    test('uses a generic name when the email part is too short', () {
      const user = AppUser(uid: 'u1', email: 'a@mail.com', displayName: 'x');
      expect(InitialDisplayName.of(user), InitialDisplayName.anonymous);
    });

    test('cuts the email part to 40 characters', () {
      final user = AppUser(uid: 'u1', email: '${'a' * 50}@mail.com');
      expect(InitialDisplayName.fallback(user), 'a' * 40);
    });
  });
}
