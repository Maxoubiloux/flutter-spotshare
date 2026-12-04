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
}
