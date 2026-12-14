import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';

/// Translates a domain [Failure] into a message for the user.
///
/// Lives in core (not in the domain) because it needs a [BuildContext]:
/// the domain stays free of Flutter and only knows the failure type.
extension FailureL10n on Failure {
  String toMessage(BuildContext context) {
    final l10n = context.l10n;
    // Exhaustive switch on the sealed class, without `default`: adding a new
    // Failure subclass breaks compilation here until it gets a message.
    return switch (this) {
      NetworkFailure(:final message) => switch (message) {
        // GPS too slow and no known position (LocationRepositoryImpl).
        'location-timeout' => l10n.locationUnavailable,
        _ => l10n.errorNetwork,
      },
      PermissionFailure(:final message) => switch (message) {
        'location-denied' => l10n.locationDenied,
        'location-disabled' => l10n.locationDisabled,
        'camera-denied' => l10n.mediaCameraDenied,
        'gallery-denied' => l10n.mediaGalleryDenied,
        _ => l10n.errorPermission,
      },
      NotFoundFailure() => l10n.errorNotFound,
      // The message is a code set by the domain rules (see SpotRules).
      ValidationFailure(:final message) => switch (message) {
        'title-length' => l10n.validationTitleLength,
        'description-length' => l10n.validationDescriptionLength,
        'tags-count' => l10n.validationTagsCount,
        'photos-count' => l10n.validationPhotosCount,
        'location-required' => l10n.validationLocationRequired,
        'email-invalid' => l10n.validationEmail,
        'password-too-short' => l10n.validationPassword,
        'display-name-length' => l10n.validationDisplayName,
        'comment-length' => l10n.validationComment,
        'bio-too-long' => l10n.validationBio,
        'rating-range' => l10n.validationRating,
        'review-length' => l10n.validationReviewLength,
        _ => l10n.errorValidation,
      },
      // The message is the Firebase Auth code (see AuthRepositoryImpl).
      AuthFailure(:final message) => switch (message) {
        'invalid-credential' => l10n.authErrorInvalidCredential,
        'email-already-in-use' => l10n.authErrorEmailInUse,
        'too-many-requests' => l10n.authErrorTooManyRequests,
        'user-disabled' => l10n.authErrorUserDisabled,
        // Firebase's own minimum (6) is below ours (8, checked first by the
        // use case), so showing our rule is always accurate.
        'weak-password' => l10n.validationPassword,
        _ => l10n.errorAuth,
      },
      UnknownFailure() => l10n.errorUnknown,
    };
  }
}
