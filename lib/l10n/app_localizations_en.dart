// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SpotShare';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEmpty => 'Nothing to show yet';

  @override
  String get errorNetwork => 'No network connection';

  @override
  String get errorPermission => 'Action not allowed';

  @override
  String get errorNotFound => 'Item not found';

  @override
  String get errorValidation => 'Invalid data';

  @override
  String get errorAuth => 'Authentication error';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get navFeed => 'Discover';

  @override
  String get navMap => 'Map';

  @override
  String get navProfile => 'Profile';

  @override
  String get shellCreateSpot => 'Add a spot';

  @override
  String get placeholderComingSoon => 'Coming soon';

  @override
  String get spotCategoryCafe => 'Coffee shop';

  @override
  String get spotCategoryViewpoint => 'Viewpoint';

  @override
  String get spotCategoryStreetArt => 'Street art';

  @override
  String get spotCategoryRestaurant => 'Restaurant';

  @override
  String get spotCategoryPark => 'Park';

  @override
  String get spotCategoryOther => 'Other';

  @override
  String get spotPendingSync => 'Waiting to sync';

  @override
  String get validationTitleLength => 'Title must be 3 to 80 characters';

  @override
  String get validationDescriptionLength => '2000 characters maximum';

  @override
  String get validationTagsCount => '10 tags maximum';

  @override
  String get validationPhotosCount => 'Add 1 to 6 photos';

  @override
  String get validationLocationRequired => 'Choose a location';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authSignUpTitle => 'Create an account';

  @override
  String get authForgotPasswordTitle => 'Forgot password';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authDisplayName => 'Display name';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authWithGoogle => 'Continue with Google';

  @override
  String get authOr => 'or';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authResetHint =>
      'Enter your email: we will send you a link to choose a new password.';

  @override
  String get authSendReset => 'Send the link';

  @override
  String get authResetSent => 'Reset email sent';

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get validationEmail => 'Invalid email';

  @override
  String get validationPassword => 'At least 8 characters';

  @override
  String get validationDisplayName => '2 to 40 characters';

  @override
  String get authErrorInvalidCredential => 'Wrong email or password';

  @override
  String get authErrorEmailInUse => 'This email is already in use';

  @override
  String get authErrorTooManyRequests => 'Too many attempts, try again later';

  @override
  String get authErrorUserDisabled => 'This account has been disabled';

  @override
  String get locationDenied => 'Allow location access to use your position';

  @override
  String get locationDisabled => 'Turn on device location';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get locationUnavailable => 'Position unavailable';

  @override
  String get mediaCamera => 'Take a photo';

  @override
  String get mediaGallery => 'Choose from gallery';

  @override
  String get mediaAddPhoto => 'Add a photo';

  @override
  String get mediaRemovePhoto => 'Remove photo';

  @override
  String get mediaUsePhoto => 'Use this photo';

  @override
  String get mediaCameraDenied => 'Camera access is denied';

  @override
  String get mediaGalleryDenied => 'Photo access is denied';

  @override
  String get mediaOpenSettings => 'Open settings';

  @override
  String mediaUploading(int percent) {
    return 'Uploading photos… $percent%';
  }

  @override
  String get commentsTitle => 'Comments';

  @override
  String get commentsEmpty => 'Be the first to comment';

  @override
  String get commentsHint => 'Add a comment…';

  @override
  String get commentsSend => 'Send';

  @override
  String get commentsDelete => 'Delete comment';

  @override
  String get commentsAnonymous => 'User';

  @override
  String commentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: 'No comments',
    );
    return '$_temp0';
  }

  @override
  String get validationComment => 'Between 1 and 500 characters';

  @override
  String get likeAdd => 'Add to favourites';

  @override
  String get likeRemove => 'Remove from favourites';

  @override
  String likeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
      zero: 'No likes',
    );
    return '$_temp0';
  }

  @override
  String get likeError => 'Could not update favourite';

  @override
  String get profileTitle => 'My profile';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileBioHint => 'Tell us about your favourite spots';

  @override
  String get profileChangeAvatar => 'Change photo';

  @override
  String get profileFromCamera => 'Camera';

  @override
  String get profileFromGallery => 'Gallery';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String profileSpotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '1 spot',
      zero: 'No spots',
    );
    return '$_temp0';
  }

  @override
  String get validationBio => '280 characters maximum';

  @override
  String get ratingTitle => 'Rate this spot';

  @override
  String get ratingYourReview => 'Your review (optional)';

  @override
  String get ratingSubmit => 'Submit';

  @override
  String ratingAverage(String avg) {
    return '$avg out of 5';
  }

  @override
  String ratingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'No reviews',
    );
    return '$_temp0';
  }

  @override
  String get ratingReviewsTitle => 'Community reviews';

  @override
  String get ratingReviewsEmpty => 'No reviews yet';

  @override
  String ratingStarLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get ratingRated => 'You rated this spot';

  @override
  String get validationRating => 'Pick a rating from 1 to 5';

  @override
  String get validationReviewLength => '500 characters maximum';

  @override
  String get annotationTitle => 'Annotate photo';

  @override
  String get annotationUndo => 'Undo';

  @override
  String get annotationRedo => 'Redo';

  @override
  String get annotationClear => 'Clear all';

  @override
  String get annotationWidth => 'Stroke width';

  @override
  String annotationColor(String name) {
    return '$name colour';
  }

  @override
  String get annotationColorRed => 'Red';

  @override
  String get annotationColorPrimary => 'Primary';

  @override
  String get annotationColorSecondary => 'Secondary';

  @override
  String get annotationColorTertiary => 'Tertiary';

  @override
  String get annotationColorWhite => 'White';

  @override
  String get annotationColorBlack => 'Black';

  @override
  String get annotationDone => 'Done';

  @override
  String get annotationExporting => 'Saving image…';

  @override
  String get detailNotFound => 'This spot no longer exists';

  @override
  String get detailTitle => 'Spot details';

  @override
  String get detailAddress => 'Address';

  @override
  String get detailTags => 'Tags';

  @override
  String detailBy(String name) {
    return 'Shared by $name';
  }

  @override
  String detailCreatedOn(String date) {
    return 'Added on $date';
  }

  @override
  String get detailSeeMore => 'See more';

  @override
  String get detailSeeLess => 'See less';

  @override
  String get detailEdit => 'Edit';

  @override
  String detailPhotoLabel(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get detailCloseGallery => 'Close gallery';

  @override
  String get detailPreviousPhoto => 'Previous photo';

  @override
  String get detailNextPhoto => 'Next photo';

  @override
  String get editorCreateTitle => 'New spot';

  @override
  String get editorEditTitle => 'Edit spot';

  @override
  String get editorTitle => 'Title';

  @override
  String get editorDescription => 'Description';

  @override
  String get editorTags => 'Tags';

  @override
  String get editorTagsHint => 'Add a tag then press Enter';

  @override
  String get editorPhotos => 'Photos';

  @override
  String get editorAnnotateHint => 'Tap a new photo to annotate it';

  @override
  String get editorLocation => 'Location';

  @override
  String get editorUseMyPosition => 'Use my position';

  @override
  String get editorSearchAddress => 'Search an address';

  @override
  String get editorPublish => 'Publish';

  @override
  String get editorSaveChanges => 'Save changes';

  @override
  String get editorPublished => 'Spot saved';

  @override
  String get editorDelete => 'Delete spot';

  @override
  String get editorDeleteConfirm => 'Delete this spot permanently?';

  @override
  String get editorDiscardConfirm => 'Discard changes?';

  @override
  String get feedEmpty => 'No spots yet';

  @override
  String get feedAddSpot => 'Add a spot';

  @override
  String get feedAllCategories => 'All';

  @override
  String get feedOpenDetail => 'View spot';

  @override
  String get feedVideoLabel => 'Spot video';

  @override
  String get mapTitle => 'Map';

  @override
  String mapRadius(int km) {
    return '$km km';
  }

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapNoSpots => 'No spots within this radius';

  @override
  String mapDistance(String km) {
    return '$km km away';
  }

  @override
  String get mapViewSpot => 'View spot';

  @override
  String get mapShowList => 'List';

  @override
  String get mapShowMap => 'Map';

  @override
  String get mapLocationDenied => 'Location unavailable: map centred on Paris';

  @override
  String get mapOpenSettings => 'Open settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get settingsLanguageFr => 'French';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsAbout => 'About';

  @override
  String get dashboardMySpots => 'My spots';

  @override
  String get dashboardFavorites => 'My favourites';

  @override
  String get dashboardNoSpots => 'You haven\'t shared any spot yet';

  @override
  String get dashboardNoFavorites => 'No favourites yet';

  @override
  String get dashboardCreateFirst => 'Share my first spot';

  @override
  String get shareAction => 'Share';

  @override
  String shareMessage(String title, String url) {
    return 'Check out \"$title\" on SpotShare: $url';
  }

  @override
  String get shareSubject => 'A spot to discover';

  @override
  String get syncOffline => 'Offline — your actions will be sent later';

  @override
  String get syncInProgress => 'Syncing…';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending actions',
      one: '1 pending action',
    );
    return '$_temp0';
  }

  @override
  String get syncFailed => 'Some actions could not be sent';

  @override
  String get syncRetry => 'Retry';

  @override
  String get syncDiscard => 'Discard';

  @override
  String get syncDone => 'Everything is synced';

  @override
  String get syncOpCreateSpot => 'New spot';

  @override
  String get syncOpUpdateSpot => 'Spot edition';

  @override
  String get syncOpLike => 'Like';

  @override
  String get syncOpComment => 'Comment';

  @override
  String get syncOpRating => 'Rating';
}
