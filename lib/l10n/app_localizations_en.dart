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
}
