// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'SpotShare';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEmpty => 'Rien à afficher pour le moment';

  @override
  String get errorNetwork => 'Pas de connexion réseau';

  @override
  String get errorPermission => 'Action non autorisée';

  @override
  String get errorNotFound => 'Élément introuvable';

  @override
  String get errorValidation => 'Données invalides';

  @override
  String get errorAuth => 'Erreur d\'authentification';

  @override
  String get errorUnknown => 'Une erreur est survenue';

  @override
  String get navFeed => 'Découvrir';

  @override
  String get navMap => 'Carte';

  @override
  String get navProfile => 'Profil';

  @override
  String get shellCreateSpot => 'Ajouter un spot';

  @override
  String get placeholderComingSoon => 'Bientôt disponible';
}
