import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Application name, shown in the task switcher.
  ///
  /// In fr, this message translates to:
  /// **'SpotShare'**
  String get appTitle;

  /// Button that retries a failed action.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// Button that cancels an action or closes a dialog.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// Button that saves a form.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// Button that deletes an item.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// Default message of an empty list.
  ///
  /// In fr, this message translates to:
  /// **'Rien à afficher pour le moment'**
  String get commonEmpty;

  /// Shown for a NetworkFailure.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion réseau'**
  String get errorNetwork;

  /// Shown for a PermissionFailure.
  ///
  /// In fr, this message translates to:
  /// **'Action non autorisée'**
  String get errorPermission;

  /// Shown for a NotFoundFailure.
  ///
  /// In fr, this message translates to:
  /// **'Élément introuvable'**
  String get errorNotFound;

  /// Shown for a ValidationFailure.
  ///
  /// In fr, this message translates to:
  /// **'Données invalides'**
  String get errorValidation;

  /// Shown for an AuthFailure.
  ///
  /// In fr, this message translates to:
  /// **'Erreur d\'authentification'**
  String get errorAuth;

  /// Shown for an UnknownFailure or any unexpected error.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get errorUnknown;

  /// Navigation destination: the immersive feed.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir'**
  String get navFeed;

  /// Navigation destination: the map.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get navMap;

  /// Navigation destination: the user profile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// Tooltip of the floating button that opens the spot creation form.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un spot'**
  String get shellCreateSpot;

  /// Body of a temporary page whose screen is not built yet.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get placeholderComingSoon;

  /// Spot category: coffee shop.
  ///
  /// In fr, this message translates to:
  /// **'Café'**
  String get spotCategoryCafe;

  /// Spot category: viewpoint / panorama.
  ///
  /// In fr, this message translates to:
  /// **'Point de vue'**
  String get spotCategoryViewpoint;

  /// Spot category: street art.
  ///
  /// In fr, this message translates to:
  /// **'Street art'**
  String get spotCategoryStreetArt;

  /// Spot category: restaurant.
  ///
  /// In fr, this message translates to:
  /// **'Restaurant'**
  String get spotCategoryRestaurant;

  /// Spot category: park / garden.
  ///
  /// In fr, this message translates to:
  /// **'Parc'**
  String get spotCategoryPark;

  /// Spot category: anything else.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get spotCategoryOther;

  /// Badge on a spot created or edited offline, not yet sent to the server.
  ///
  /// In fr, this message translates to:
  /// **'En attente de synchronisation'**
  String get spotPendingSync;

  /// Form error: spot title length out of bounds.
  ///
  /// In fr, this message translates to:
  /// **'Le titre doit contenir entre 3 et 80 caractères'**
  String get validationTitleLength;

  /// Form error: spot description too long.
  ///
  /// In fr, this message translates to:
  /// **'2000 caractères maximum'**
  String get validationDescriptionLength;

  /// Form error: too many tags.
  ///
  /// In fr, this message translates to:
  /// **'10 tags maximum'**
  String get validationTagsCount;

  /// Form error: number of photos out of bounds.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez entre 1 et 6 photos'**
  String get validationPhotosCount;

  /// Form error: no location picked.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une localisation'**
  String get validationLocationRequired;

  /// Title of the login page.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get authSignInTitle;

  /// Title of the register page.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get authSignUpTitle;

  /// Title of the password reset page.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get authForgotPasswordTitle;

  /// Label of the email field.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// Label of the password field.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get authPassword;

  /// Label of the display name field (register).
  ///
  /// In fr, this message translates to:
  /// **'Pseudo'**
  String get authDisplayName;

  /// Tooltip of the button that reveals the password.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get authShowPassword;

  /// Tooltip of the button that hides the password.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get authHidePassword;

  /// Submit button of the login page.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authSignIn;

  /// Submit button of the register page, and link to it.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get authSignUp;

  /// Google sign-in button.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get authWithGoogle;

  /// Separator between the email form and the Google button.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get authOr;

  /// Link from the login page to the reset page.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get authForgotPassword;

  /// Explanation on the password reset page.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre email : nous vous enverrons un lien pour choisir un nouveau mot de passe.'**
  String get authResetHint;

  /// Submit button of the password reset page.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get authSendReset;

  /// Snackbar after the reset email was sent.
  ///
  /// In fr, this message translates to:
  /// **'Email de réinitialisation envoyé'**
  String get authResetSent;

  /// Text before the sign-up link on the login page.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get authNoAccount;

  /// Sign-out button.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get authSignOut;

  /// Form error: malformed email.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get validationEmail;

  /// Form error: password too short.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get validationPassword;

  /// Form error: display name length out of bounds.
  ///
  /// In fr, this message translates to:
  /// **'Entre 2 et 40 caractères'**
  String get validationDisplayName;

  /// Auth error: wrong email or password.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect'**
  String get authErrorInvalidCredential;

  /// Auth error: an account already exists with this email.
  ///
  /// In fr, this message translates to:
  /// **'Cet email est déjà utilisé'**
  String get authErrorEmailInUse;

  /// Auth error: rate limited by Firebase.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives, réessayez plus tard'**
  String get authErrorTooManyRequests;

  /// Auth error: account disabled by an admin.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte a été désactivé'**
  String get authErrorUserDisabled;

  /// Location permission refused.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez la localisation pour utiliser votre position'**
  String get locationDenied;

  /// Location turned off in the device settings.
  ///
  /// In fr, this message translates to:
  /// **'Activez la localisation de l\'appareil'**
  String get locationDisabled;

  /// Button opening the app settings to grant the location permission.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get locationOpenSettings;

  /// No GPS fix in time and no known position.
  ///
  /// In fr, this message translates to:
  /// **'Position indisponible'**
  String get locationUnavailable;

  /// Photo source: camera.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get mediaCamera;

  /// Photo source: gallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans la galerie'**
  String get mediaGallery;

  /// Button adding a photo to a spot.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get mediaAddPhoto;

  /// Button removing a photo from a spot.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get mediaRemovePhoto;

  /// Validates the photo on the full-screen preview.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser cette photo'**
  String get mediaUsePhoto;

  /// Camera permission refused.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès à l\'appareil photo est refusé'**
  String get mediaCameraDenied;

  /// Photo library permission refused.
  ///
  /// In fr, this message translates to:
  /// **'L\'accès aux photos est refusé'**
  String get mediaGalleryDenied;

  /// Button opening the app settings after a refused permission.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get mediaOpenSettings;

  /// Upload progress of the spot photos.
  ///
  /// In fr, this message translates to:
  /// **'Envoi des photos… {percent} %'**
  String mediaUploading(int percent);

  /// No description provided for @commentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commentaires'**
  String get commentsTitle;

  /// No description provided for @commentsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Soyez le premier à commenter'**
  String get commentsEmpty;

  /// No description provided for @commentsHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un commentaire…'**
  String get commentsHint;

  /// No description provided for @commentsSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get commentsSend;

  /// No description provided for @commentsDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le commentaire'**
  String get commentsDelete;

  /// No description provided for @commentsAnonymous.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get commentsAnonymous;

  /// No description provided for @commentsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun commentaire} =1{1 commentaire} other{{count} commentaires}}'**
  String commentsCount(int count);

  /// No description provided for @validationComment.
  ///
  /// In fr, this message translates to:
  /// **'Entre 1 et 500 caractères'**
  String get validationComment;

  /// No description provided for @likeAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get likeAdd;

  /// No description provided for @likeRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get likeRemove;

  /// No description provided for @likeCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun j\'aime} =1{1 j\'aime} other{{count} j\'aime}}'**
  String likeCount(int count);

  /// No description provided for @likeError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour le favori'**
  String get likeError;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get profileTitle;

  /// No description provided for @profileEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEdit;

  /// No description provided for @profileSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get profileSettings;

  /// No description provided for @profileBio.
  ///
  /// In fr, this message translates to:
  /// **'Bio'**
  String get profileBio;

  /// No description provided for @profileBioHint.
  ///
  /// In fr, this message translates to:
  /// **'Parlez de vos spots préférés'**
  String get profileBioHint;

  /// No description provided for @profileChangeAvatar.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get profileChangeAvatar;

  /// No description provided for @profileFromCamera.
  ///
  /// In fr, this message translates to:
  /// **'Appareil photo'**
  String get profileFromCamera;

  /// No description provided for @profileFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Galerie'**
  String get profileFromGallery;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour'**
  String get profileSaved;

  /// No description provided for @profileSpotsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun spot} =1{1 spot} other{{count} spots}}'**
  String profileSpotsCount(int count);

  /// No description provided for @validationBio.
  ///
  /// In fr, this message translates to:
  /// **'280 caractères maximum'**
  String get validationBio;

  /// No description provided for @ratingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Noter ce spot'**
  String get ratingTitle;

  /// No description provided for @ratingYourReview.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis (facultatif)'**
  String get ratingYourReview;

  /// No description provided for @ratingSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get ratingSubmit;

  /// No description provided for @ratingAverage.
  ///
  /// In fr, this message translates to:
  /// **'{avg} sur 5'**
  String ratingAverage(String avg);

  /// No description provided for @ratingCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun avis} =1{1 avis} other{{count} avis}}'**
  String ratingCount(int count);

  /// No description provided for @ratingReviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avis de la communauté'**
  String get ratingReviewsTitle;

  /// No description provided for @ratingReviewsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun avis pour l\'instant'**
  String get ratingReviewsEmpty;

  /// No description provided for @ratingStarLabel.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 étoile} other{{n} étoiles}}'**
  String ratingStarLabel(int n);

  /// No description provided for @ratingRated.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez noté ce spot'**
  String get ratingRated;

  /// No description provided for @validationRating.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une note entre 1 et 5'**
  String get validationRating;

  /// No description provided for @validationReviewLength.
  ///
  /// In fr, this message translates to:
  /// **'500 caractères maximum'**
  String get validationReviewLength;

  /// Title of the photo annotation editor.
  ///
  /// In fr, this message translates to:
  /// **'Annoter la photo'**
  String get annotationTitle;

  /// Removes the last stroke.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get annotationUndo;

  /// Puts back the last removed stroke.
  ///
  /// In fr, this message translates to:
  /// **'Rétablir'**
  String get annotationRedo;

  /// Removes every stroke.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get annotationClear;

  /// Label of the stroke width slider.
  ///
  /// In fr, this message translates to:
  /// **'Épaisseur'**
  String get annotationWidth;

  /// Accessibility label of a colour of the palette.
  ///
  /// In fr, this message translates to:
  /// **'Couleur {name}'**
  String annotationColor(String name);

  /// No description provided for @annotationColorRed.
  ///
  /// In fr, this message translates to:
  /// **'rouge'**
  String get annotationColorRed;

  /// No description provided for @annotationColorPrimary.
  ///
  /// In fr, this message translates to:
  /// **'principale'**
  String get annotationColorPrimary;

  /// No description provided for @annotationColorSecondary.
  ///
  /// In fr, this message translates to:
  /// **'secondaire'**
  String get annotationColorSecondary;

  /// No description provided for @annotationColorTertiary.
  ///
  /// In fr, this message translates to:
  /// **'tertiaire'**
  String get annotationColorTertiary;

  /// No description provided for @annotationColorWhite.
  ///
  /// In fr, this message translates to:
  /// **'blanche'**
  String get annotationColorWhite;

  /// No description provided for @annotationColorBlack.
  ///
  /// In fr, this message translates to:
  /// **'noire'**
  String get annotationColorBlack;

  /// Exports the annotated photo.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get annotationDone;

  /// Shown while the annotated photo is saved.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement de l\'image…'**
  String get annotationExporting;

  /// No description provided for @detailNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce spot n’existe plus'**
  String get detailNotFound;

  /// No description provided for @detailTitle.
  ///
  /// In fr, this message translates to:
  /// **'Fiche spot'**
  String get detailTitle;

  /// No description provided for @detailAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get detailAddress;

  /// No description provided for @detailTags.
  ///
  /// In fr, this message translates to:
  /// **'Tags'**
  String get detailTags;

  /// No description provided for @detailBy.
  ///
  /// In fr, this message translates to:
  /// **'Partagé par {name}'**
  String detailBy(String name);

  /// No description provided for @detailCreatedOn.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté le {date}'**
  String detailCreatedOn(String date);

  /// No description provided for @detailSeeMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get detailSeeMore;

  /// No description provided for @detailSeeLess.
  ///
  /// In fr, this message translates to:
  /// **'Voir moins'**
  String get detailSeeLess;

  /// No description provided for @detailEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get detailEdit;

  /// No description provided for @detailPhotoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photo {index} sur {count}'**
  String detailPhotoLabel(int index, int count);

  /// No description provided for @detailCloseGallery.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la galerie'**
  String get detailCloseGallery;

  /// No description provided for @detailPreviousPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo précédente'**
  String get detailPreviousPhoto;

  /// No description provided for @detailNextPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo suivante'**
  String get detailNextPhoto;

  /// No description provided for @editorCreateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau spot'**
  String get editorCreateTitle;

  /// No description provided for @editorEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le spot'**
  String get editorEditTitle;

  /// No description provided for @editorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get editorTitle;

  /// No description provided for @editorDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get editorDescription;

  /// No description provided for @editorTags.
  ///
  /// In fr, this message translates to:
  /// **'Tags'**
  String get editorTags;

  /// No description provided for @editorTagsHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un tag puis Entrée'**
  String get editorTagsHint;

  /// No description provided for @editorPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Photos'**
  String get editorPhotos;

  /// No description provided for @editorAnnotateHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une nouvelle photo pour l’annoter'**
  String get editorAnnotateHint;

  /// No description provided for @editorLocation.
  ///
  /// In fr, this message translates to:
  /// **'Localisation'**
  String get editorLocation;

  /// No description provided for @editorUseMyPosition.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ma position'**
  String get editorUseMyPosition;

  /// No description provided for @editorSearchAddress.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une adresse'**
  String get editorSearchAddress;

  /// No description provided for @editorPublish.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get editorPublish;

  /// No description provided for @editorSaveChanges.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get editorSaveChanges;

  /// No description provided for @editorPublished.
  ///
  /// In fr, this message translates to:
  /// **'Spot enregistré'**
  String get editorPublished;

  /// No description provided for @editorDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le spot'**
  String get editorDelete;

  /// No description provided for @editorDeleteConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement ce spot ?'**
  String get editorDeleteConfirm;

  /// No description provided for @editorDiscardConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner les modifications ?'**
  String get editorDiscardConfirm;

  /// No description provided for @feedEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun spot pour l’instant'**
  String get feedEmpty;

  /// No description provided for @feedAddSpot.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un spot'**
  String get feedAddSpot;

  /// No description provided for @feedAllCategories.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get feedAllCategories;

  /// No description provided for @feedOpenDetail.
  ///
  /// In fr, this message translates to:
  /// **'Voir le spot'**
  String get feedOpenDetail;

  /// No description provided for @feedVideoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo du spot'**
  String get feedVideoLabel;

  /// No description provided for @mapTitle.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get mapTitle;

  /// No description provided for @mapRadius.
  ///
  /// In fr, this message translates to:
  /// **'{km} km'**
  String mapRadius(int km);

  /// No description provided for @mapMyLocation.
  ///
  /// In fr, this message translates to:
  /// **'Ma position'**
  String get mapMyLocation;

  /// No description provided for @mapNoSpots.
  ///
  /// In fr, this message translates to:
  /// **'Aucun spot dans ce rayon'**
  String get mapNoSpots;

  /// No description provided for @mapDistance.
  ///
  /// In fr, this message translates to:
  /// **'à {km} km'**
  String mapDistance(String km);

  /// No description provided for @mapViewSpot.
  ///
  /// In fr, this message translates to:
  /// **'Voir le spot'**
  String get mapViewSpot;

  /// No description provided for @mapShowList.
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get mapShowList;

  /// No description provided for @mapShowMap.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get mapShowMap;

  /// No description provided for @mapLocationDenied.
  ///
  /// In fr, this message translates to:
  /// **'Position indisponible : la carte est centrée sur Paris'**
  String get mapLocationDenied;

  /// No description provided for @mapOpenSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get mapOpenSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageFr.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLanguageFr;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In fr, this message translates to:
  /// **'Anglais'**
  String get settingsLanguageEn;

  /// No description provided for @settingsAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get settingsAbout;

  /// No description provided for @dashboardMySpots.
  ///
  /// In fr, this message translates to:
  /// **'Mes spots'**
  String get dashboardMySpots;

  /// No description provided for @dashboardFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get dashboardFavorites;

  /// No description provided for @dashboardNoSpots.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez encore partagé aucun spot'**
  String get dashboardNoSpots;

  /// No description provided for @dashboardNoFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Aucun favori pour l\'instant'**
  String get dashboardNoFavorites;

  /// No description provided for @dashboardCreateFirst.
  ///
  /// In fr, this message translates to:
  /// **'Partager mon premier spot'**
  String get dashboardCreateFirst;

  /// No description provided for @shareAction.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get shareAction;

  /// No description provided for @shareMessage.
  ///
  /// In fr, this message translates to:
  /// **'Découvre « {title} » sur SpotShare : {url}'**
  String shareMessage(String title, String url);

  /// No description provided for @shareSubject.
  ///
  /// In fr, this message translates to:
  /// **'Un spot à découvrir'**
  String get shareSubject;

  /// No description provided for @syncOffline.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne — vos actions seront envoyées plus tard'**
  String get syncOffline;

  /// No description provided for @syncInProgress.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation…'**
  String get syncInProgress;

  /// No description provided for @syncPending.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 action en attente} other{{count} actions en attente}}'**
  String syncPending(int count);

  /// No description provided for @syncFailed.
  ///
  /// In fr, this message translates to:
  /// **'Certaines actions n\'ont pas pu être envoyées'**
  String get syncFailed;

  /// No description provided for @syncRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get syncRetry;

  /// No description provided for @syncDiscard.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get syncDiscard;

  /// No description provided for @syncDone.
  ///
  /// In fr, this message translates to:
  /// **'Tout est synchronisé'**
  String get syncDone;

  /// No description provided for @syncOpCreateSpot.
  ///
  /// In fr, this message translates to:
  /// **'Création d\'un spot'**
  String get syncOpCreateSpot;

  /// No description provided for @syncOpUpdateSpot.
  ///
  /// In fr, this message translates to:
  /// **'Modification d\'un spot'**
  String get syncOpUpdateSpot;

  /// No description provided for @syncOpLike.
  ///
  /// In fr, this message translates to:
  /// **'J\'aime'**
  String get syncOpLike;

  /// No description provided for @syncOpComment.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get syncOpComment;

  /// No description provided for @syncOpRating.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get syncOpRating;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
