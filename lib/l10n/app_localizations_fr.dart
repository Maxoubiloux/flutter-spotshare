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
  String get authSignInTitle => 'Connexion';

  @override
  String get authSignUpTitle => 'Créer un compte';

  @override
  String get authForgotPasswordTitle => 'Mot de passe oublié';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get authDisplayName => 'Pseudo';

  @override
  String get authShowPassword => 'Afficher le mot de passe';

  @override
  String get authHidePassword => 'Masquer le mot de passe';

  @override
  String get authSignIn => 'Se connecter';

  @override
  String get authSignUp => 'S\'inscrire';

  @override
  String get authWithGoogle => 'Continuer avec Google';

  @override
  String get authOr => 'ou';

  @override
  String get authForgotPassword => 'Mot de passe oublié ?';

  @override
  String get authResetHint =>
      'Saisissez votre email : nous vous enverrons un lien pour choisir un nouveau mot de passe.';

  @override
  String get authSendReset => 'Envoyer le lien';

  @override
  String get authResetSent => 'Email de réinitialisation envoyé';

  @override
  String get authNoAccount => 'Pas encore de compte ?';

  @override
  String get authSignOut => 'Se déconnecter';

  @override
  String get validationEmail => 'Email invalide';

  @override
  String get validationPassword => '8 caractères minimum';

  @override
  String get validationDisplayName => 'Entre 2 et 40 caractères';

  @override
  String get authErrorInvalidCredential => 'Email ou mot de passe incorrect';

  @override
  String get authErrorEmailInUse => 'Cet email est déjà utilisé';

  @override
  String get authErrorTooManyRequests =>
      'Trop de tentatives, réessayez plus tard';

  @override
  String get authErrorUserDisabled => 'Ce compte a été désactivé';

  @override
  String get locationDenied =>
      'Autorisez la localisation pour utiliser votre position';

  @override
  String get locationDisabled => 'Activez la localisation de l\'appareil';

  @override
  String get locationOpenSettings => 'Ouvrir les réglages';

  @override
  String get locationUnavailable => 'Position indisponible';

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

  @override
  String get commentsTitle => 'Commentaires';

  @override
  String get commentsEmpty => 'Soyez le premier à commenter';

  @override
  String get commentsHint => 'Ajouter un commentaire…';

  @override
  String get commentsSend => 'Envoyer';

  @override
  String get commentsDelete => 'Supprimer le commentaire';

  @override
  String get commentsAnonymous => 'Utilisateur';

  @override
  String commentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Aucun commentaire',
    );
    return '$_temp0';
  }

  @override
  String get validationComment => 'Entre 1 et 500 caractères';

  @override
  String get likeAdd => 'Ajouter aux favoris';

  @override
  String get likeRemove => 'Retirer des favoris';

  @override
  String likeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count j\'aime',
      one: '1 j\'aime',
      zero: 'Aucun j\'aime',
    );
    return '$_temp0';
  }

  @override
  String get likeError => 'Impossible de mettre à jour le favori';

  @override
  String get profileTitle => 'Mon profil';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profileSettings => 'Réglages';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileBioHint => 'Parlez de vos spots préférés';

  @override
  String get profileChangeAvatar => 'Changer la photo';

  @override
  String get profileFromCamera => 'Appareil photo';

  @override
  String get profileFromGallery => 'Galerie';

  @override
  String get profileSaved => 'Profil mis à jour';

  @override
  String profileSpotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots',
      one: '1 spot',
      zero: 'Aucun spot',
    );
    return '$_temp0';
  }

  @override
  String get validationBio => '280 caractères maximum';

  @override
  String get ratingTitle => 'Noter ce spot';

  @override
  String get ratingYourReview => 'Votre avis (facultatif)';

  @override
  String get ratingSubmit => 'Valider';

  @override
  String ratingAverage(String avg) {
    return '$avg sur 5';
  }

  @override
  String ratingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
      zero: 'Aucun avis',
    );
    return '$_temp0';
  }

  @override
  String get ratingReviewsTitle => 'Avis de la communauté';

  @override
  String get ratingReviewsEmpty => 'Aucun avis pour l\'instant';

  @override
  String ratingStarLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n étoiles',
      one: '1 étoile',
    );
    return '$_temp0';
  }

  @override
  String get ratingRated => 'Vous avez noté ce spot';

  @override
  String get validationRating => 'Choisissez une note entre 1 et 5';

  @override
  String get validationReviewLength => '500 caractères maximum';

  @override
  String get annotationTitle => 'Annoter la photo';

  @override
  String get annotationUndo => 'Annuler';

  @override
  String get annotationRedo => 'Rétablir';

  @override
  String get annotationClear => 'Tout effacer';

  @override
  String get annotationWidth => 'Épaisseur';

  @override
  String annotationColor(String name) {
    return 'Couleur $name';
  }

  @override
  String get annotationColorRed => 'rouge';

  @override
  String get annotationColorPrimary => 'principale';

  @override
  String get annotationColorSecondary => 'secondaire';

  @override
  String get annotationColorTertiary => 'tertiaire';

  @override
  String get annotationColorWhite => 'blanche';

  @override
  String get annotationColorBlack => 'noire';

  @override
  String get annotationDone => 'Valider';

  @override
  String get annotationExporting => 'Enregistrement de l\'image…';

  @override
  String get detailNotFound => 'Ce spot n’existe plus';

  @override
  String get detailTitle => 'Fiche spot';

  @override
  String get detailAddress => 'Adresse';

  @override
  String get detailTags => 'Tags';

  @override
  String detailBy(String name) {
    return 'Partagé par $name';
  }

  @override
  String detailCreatedOn(String date) {
    return 'Ajouté le $date';
  }

  @override
  String get detailSeeMore => 'Voir plus';

  @override
  String get detailSeeLess => 'Voir moins';

  @override
  String get detailEdit => 'Modifier';

  @override
  String detailPhotoLabel(int index, int count) {
    return 'Photo $index sur $count';
  }

  @override
  String get detailCloseGallery => 'Fermer la galerie';

  @override
  String get detailPreviousPhoto => 'Photo précédente';

  @override
  String get detailNextPhoto => 'Photo suivante';

  @override
  String get editorCreateTitle => 'Nouveau spot';

  @override
  String get editorEditTitle => 'Modifier le spot';

  @override
  String get editorTitle => 'Titre';

  @override
  String get editorDescription => 'Description';

  @override
  String get editorTags => 'Tags';

  @override
  String get editorTagsHint => 'Ajouter un tag puis Entrée';

  @override
  String get editorPhotos => 'Photos';

  @override
  String get editorAnnotateHint => 'Touchez une nouvelle photo pour l’annoter';

  @override
  String get editorLocation => 'Localisation';

  @override
  String get editorUseMyPosition => 'Utiliser ma position';

  @override
  String get editorSearchAddress => 'Rechercher une adresse';

  @override
  String get editorPublish => 'Publier';

  @override
  String get editorSaveChanges => 'Enregistrer les modifications';

  @override
  String get editorPublished => 'Spot enregistré';

  @override
  String get editorDelete => 'Supprimer le spot';

  @override
  String get editorDeleteConfirm => 'Supprimer définitivement ce spot ?';

  @override
  String get editorDiscardConfirm => 'Abandonner les modifications ?';

  @override
  String get feedEmpty => 'Aucun spot pour l’instant';

  @override
  String get feedAddSpot => 'Ajouter un spot';

  @override
  String get feedAllCategories => 'Tout';

  @override
  String get feedOpenDetail => 'Voir le spot';

  @override
  String get feedVideoLabel => 'Vidéo du spot';

  @override
  String get mapTitle => 'Carte';

  @override
  String mapRadius(int km) {
    return '$km km';
  }

  @override
  String get mapMyLocation => 'Ma position';

  @override
  String get mapNoSpots => 'Aucun spot dans ce rayon';

  @override
  String mapDistance(String km) {
    return 'à $km km';
  }

  @override
  String get mapViewSpot => 'Voir le spot';

  @override
  String get mapShowList => 'Liste';

  @override
  String get mapShowMap => 'Carte';

  @override
  String get mapLocationDenied =>
      'Position indisponible : la carte est centrée sur Paris';

  @override
  String get mapOpenSettings => 'Ouvrir les réglages';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue du téléphone';

  @override
  String get settingsLanguageFr => 'Français';

  @override
  String get settingsLanguageEn => 'Anglais';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get dashboardMySpots => 'Mes spots';

  @override
  String get dashboardFavorites => 'Mes favoris';

  @override
  String get dashboardNoSpots => 'Vous n\'avez encore partagé aucun spot';

  @override
  String get dashboardNoFavorites => 'Aucun favori pour l\'instant';

  @override
  String get dashboardCreateFirst => 'Partager mon premier spot';

  @override
  String get shareAction => 'Partager';

  @override
  String shareMessage(String title, String url) {
    return 'Découvre « $title » sur SpotShare : $url';
  }

  @override
  String get shareSubject => 'Un spot à découvrir';

  @override
  String get syncOffline =>
      'Hors ligne — vos actions seront envoyées plus tard';

  @override
  String get syncInProgress => 'Synchronisation…';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions en attente',
      one: '1 action en attente',
    );
    return '$_temp0';
  }

  @override
  String get syncFailed => 'Certaines actions n\'ont pas pu être envoyées';

  @override
  String get syncRetry => 'Réessayer';

  @override
  String get syncDiscard => 'Abandonner';

  @override
  String get syncDone => 'Tout est synchronisé';

  @override
  String get syncOpCreateSpot => 'Création d\'un spot';

  @override
  String get syncOpUpdateSpot => 'Modification d\'un spot';

  @override
  String get syncOpLike => 'J\'aime';

  @override
  String get syncOpComment => 'Commentaire';

  @override
  String get syncOpRating => 'Note';
}
