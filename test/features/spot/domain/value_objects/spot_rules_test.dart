import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';

void main() {
  const validDraft = SpotDraft(
    title: 'Café des Arts',
    description: 'Un super café.',
    tags: ['coffee'],
    lat: 48.85,
    lng: 2.35,
    localPhotoPaths: ['/tmp/a.jpg'],
  );

  group('validateTitle', () {
    test('rejects a title shorter than 3 characters', () {
      expect(SpotRules.validateTitle('ab')?.message, 'title-length');
      // Spaces do not count.
      expect(SpotRules.validateTitle('  ab  ')?.message, 'title-length');
    });

    test('accepts 3 and 80 characters, rejects 81', () {
      expect(SpotRules.validateTitle('abc'), isNull);
      expect(SpotRules.validateTitle('a' * 80), isNull);
      expect(SpotRules.validateTitle('a' * 81)?.message, 'title-length');
    });
  });

  test('rejects a description longer than 2000 characters', () {
    expect(SpotRules.validateDescription('a' * 2000), isNull);
    expect(
      SpotRules.validateDescription('a' * 2001)?.message,
      'description-length',
    );
  });

  test('rejects more than 10 tags', () {
    expect(SpotRules.validateTags(List.filled(10, 't')), isNull);
    expect(SpotRules.validateTags(List.filled(11, 't'))?.message, 'tags-count');
  });

  test('rejects 0 and 7 photos', () {
    expect(SpotRules.validatePhotos(0)?.message, 'photos-count');
    expect(SpotRules.validatePhotos(7)?.message, 'photos-count');
    expect(SpotRules.validatePhotos(1), isNull);
    expect(SpotRules.validatePhotos(6), isNull);
  });

  test('requires both latitude and longitude', () {
    expect(
      SpotRules.validateLocation(null, 2.35)?.message,
      'location-required',
    );
    expect(
      SpotRules.validateLocation(48.85, null)?.message,
      'location-required',
    );
    expect(SpotRules.validateLocation(48.85, 2.35), isNull);
  });

  group('validateDraft', () {
    test('validateDraft returns null for a valid draft', () {
      expect(SpotRules.validateDraft(validDraft), isNull);
    });

    test('returns the first error in field order', () {
      const draft = SpotDraft(title: 'a'); // title, photos and location invalid
      expect(SpotRules.validateDraft(draft)?.field, 'title');
    });

    test('counts online photos in edition', () {
      final draft = validDraft.copyWith(
        localPhotoPaths: const [],
        photoUrls: const ['https://example.com/a.jpg'],
      );
      expect(SpotRules.validateDraft(draft), isNull);
    });
  });
}
