import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/profile/data/datasources/avatar_storage_data_source.dart';

void main() {
  test('withVersion keeps the Storage parameters and adds the version', () {
    const url =
        'https://firebasestorage.googleapis.com/v0/b/app/o/avatars%2Fu1%2Favatar.jpg'
        '?alt=media&token=abc';

    final versioned = Uri.parse(
      AvatarStorageDataSource.withVersion(url, DateTime.utc(2026, 12, 14)),
    );

    expect(versioned.path, Uri.parse(url).path);
    expect(versioned.queryParameters, {
      'alt': 'media',
      'token': 'abc',
      'v': '${DateTime.utc(2026, 12, 14).millisecondsSinceEpoch}',
    });
  });
}
