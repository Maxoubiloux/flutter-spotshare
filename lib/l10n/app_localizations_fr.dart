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

  @override
  String get spotCategoryCafe => 'Café';

  @override
  String get spotCategoryViewpoint => 'Point de vue';

  @override
  String get spotCategoryStreetArt => 'Street art';

  @override
  String get spotCategoryRestaurant => 'Restaurant';

  @override
  String get spotCategoryPark => 'Parc';

  @override
  String get spotCategoryOther => 'Autre';

  @override
  String get spotPendingSync => 'En attente de synchronisation';

  @override
  String get validationTitleLength =>
      'Le titre doit contenir entre 3 et 80 caractères';

  @override
  String get validationDescriptionLength => '2000 caractères maximum';

  @override
  String get validationTagsCount => '10 tags maximum';

  @override
  String get validationPhotosCount => 'Ajoutez entre 1 et 6 photos';

  @override
  String get validationLocationRequired => 'Choisissez une localisation';

  @override
  String get mediaCamera => 'Prendre une photo';

  @override
  String get mediaGallery => 'Choisir dans la galerie';

  @override
  String get mediaAddPhoto => 'Ajouter une photo';

  @override
  String get mediaRemovePhoto => 'Retirer la photo';

  @override
  String get mediaUsePhoto => 'Utiliser cette photo';

  @override
  String get mediaCameraDenied => 'L\'accès à l\'appareil photo est refusé';

  @override
  String get mediaGalleryDenied => 'L\'accès aux photos est refusé';

  @override
  String get mediaOpenSettings => 'Ouvrir les réglages';

  @override
  String mediaUploading(int percent) {
    return 'Envoi des photos… $percent %';
  }
}
