// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';

/// Business rules of a spot, as pure functions.
///
/// Shared by the create / update use cases **and** the form validators:
/// the form shows the error live, the use case refuses an invalid draft
/// even if the UI forgot a check. One source of truth for both.
///
/// Each function returns `null` when valid, otherwise a [ValidationFailure]
/// whose message is mapped to an ARB key in `failure_l10n.dart`.
abstract final class SpotRules {
  static const titleMin = 3;
  static const titleMax = 80;
  static const descriptionMax = 2000;
  static const tagsMax = 10;
  static const photosMin = 1;
  static const photosMax = 6;

  static ValidationFailure? validateTitle(String v) {
    final length = v.trim().length;
    if (length < titleMin || length > titleMax) {
      return const ValidationFailure('title-length', field: 'title');
    }
    return null;
  }

  static ValidationFailure? validateDescription(String v) {
    if (v.trim().length > descriptionMax) {
      return const ValidationFailure(
        'description-length',
        field: 'description',
      );
    }
    return null;
  }

  static ValidationFailure? validateTags(List<String> v) {
    if (v.length > tagsMax) {
      return const ValidationFailure('tags-count', field: 'tags');
    }
    return null;
  }

  static ValidationFailure? validatePhotos(int count) {
    if (count < photosMin || count > photosMax) {
      return const ValidationFailure('photos-count', field: 'photos');
    }
    return null;
  }

  static ValidationFailure? validateLocation(double? lat, double? lng) {
    if (lat == null || lng == null) {
      return const ValidationFailure('location-required', field: 'location');
    }
    return null;
  }

  /// First error found, in the order of the form fields, or `null`.
  static ValidationFailure? validateDraft(SpotDraft d) =>
      validateTitle(d.title) ??
      validateDescription(d.description) ??
      validateTags(d.tags) ??
      // In edition, photos already online count as well as the new ones.
      validatePhotos(d.localPhotoPaths.length + d.photoUrls.length) ??
      validateLocation(d.lat, d.lng);
}
