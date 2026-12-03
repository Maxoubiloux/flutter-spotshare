# F33 — Formulaire de création / édition de spot

> **Enablers** : F10, F13, F30, F32 · **Débloque** : F34, F40 · **Branche** : `feature/f33-spot-editor`
> **Skills à lire** : `ui-guidelines` (§10), `riverpod-state` (§Formulaire), `architecture` (§Use cases), `maps-geoloc` (§Localisation à la création), `media-annotation`, `firebase-backend` (+ `functions.md`, règles `spots`), `testing`

## 1. Objectif & exigences du sujet
Créer et modifier un spot : formulaire validé en temps réel, photos (caméra / galerie) avec prévisualisation et annotation, localisation par GPS ou recherche d'adresse, publication avec upload des photos.
Exigences couvertes : §2.4 en entier (formulaire dynamique, sélection & annotation média, localisation du spot) ; grille §4 « Formulaire de création complet avec capture photo et validation des données » ; grille §5 widget test du formulaire ; §3.2 état de soumission sealed.

## 2. Contrats
**Consommés** : `SpotDraft`, `SpotRules`, `SpotRepository`, `spotProvider` (F05) ; `SpotRepositoryImpl` et mappers (F13) ; `MediaRepository`, `PhotoUploadRepository`, `PreparePhotosForUpload`, `PhotoSourceSheet`, `PhotoThumbnailStrip`, `PermissionDeniedView` (F31) ; `AnnotationEditorPage` (F32) ; `GetCurrentPosition`, `SearchAddress`, `ReverseGeocode`, `AddressSuggestion` (F30) ; `SubmitState` (F10) ; `authStateProvider` (F10) ; `Debouncer`, `uuidProvider`, `clockProvider` (F01) ; `Routes.spotNew`, `Routes.spotEdit`, `Routes.spot`.

**Fournis** :
- Use cases (`lib/features/spot/domain/usecases/`) :
  - `CreateSpot` : `SpotRules.validateDraft` → `ValidationFailure` sans appeler le repository ; sinon `repository.create(draft.copyWith(title: draft.title.trim()))` (cf. template `domain.dart.tmpl`).
  - `UpdateSpot` : même validation, exige `draft.id != null`.
  - `DeleteSpot` : délègue `repository.delete(id)`.
- `SpotRepositoryImpl.create` / `update` (remplacent les `not-implemented` de F13), **version en ligne** :
  1. id = `draft.id ?? uuid` ;
  2. `PreparePhotosForUpload` puis upload de chaque photo vers `spots/<uid>/<id>/<n>.jpg` et de la miniature vers `.../thumb.jpg` ;
  3. `SpotDto` avec `geo` construit par `GeoFirePoint(GeoPoint(lat, lng)).data` (geoflutterfire_plus), `authorId`/`authorName` de l'utilisateur, compteurs à 0, `createdAt`/`updatedAt` serveur ;
  4. `set` Firestore (idempotent grâce à l'id client) puis upsert Drift.
  Les erreurs sont converties en `Failure`. (F34 rendra ce chemin offline-first.)
- Presentation (`lib/features/spot_editor/presentation/`) :
  - `SpotEditorController extends Notifier<SpotDraft>` (`spotEditorControllerProvider`, `NotifierProvider.autoDispose.family<…, SpotDraft, String?>` — argument = id en édition, `null` en création) : `build()` charge le spot existant en édition (`ref.read(spotRepositoryProvider).watchSpot(id).first` via un `AsyncNotifier` si nécessaire) ; méthodes `setTitle`, `setDescription`, `setCategory`, `addTag`, `removeTag`, `addPhoto(String path)`, `replacePhoto(int, String)`, `removePhoto(int)`, `setLocation({lat, lng, address})`.
  - `SpotSubmitController extends Notifier<SubmitState>` (`spotSubmitControllerProvider`, autoDispose) : `submit(SpotDraft)` → `CreateSpot` ou `UpdateSpot`.
  - `LocationPickerController extends AsyncNotifier<List<AddressSuggestion>>` : `search(String)` avec `Debouncer` 300 ms (annulé dans `ref.onDispose`), `useCurrentPosition()` → GPS + `ReverseGeocode` → `SpotEditorController.setLocation`.
  - `SpotEditorPage({String? spotId})` (routes `/spot/new` et `/spot/:id/edit`) : `Form` + `GlobalKey<FormState>` (dans un `State`, autorisé), sections en `StatelessWidget` ; `ref.listen(spotSubmitControllerProvider)` → succès : `context.go(Routes.spot(id))` ; échec : snackbar traduite.
  - Widgets : `TitleField`, `DescriptionField` (compteur 0/2000), `CategorySelector` (`ChoiceChip`), `TagsInput` (≤ 10), `PhotosSection` (`PhotoThumbnailStrip` ; tap sur une miniature → `AnnotationEditorPage` → `replacePhoto`), `LocationSection` (bouton « Ma position », `AddressSearchField` avec suggestions, aperçu de l'adresse et des coordonnées), `SubmitSpotButton` (désactivé si formulaire invalide ou `SubmitLoading`, spinner). Clés de test : `Key('spotEditor.title')`, `Key('spotEditor.submit')`, etc.
  - Validateurs de champs : appellent `SpotRules.*` et traduisent la `ValidationFailure` (une seule source de vérité).
  - Suppression (édition seulement) : bouton dans l'`AppBar` + dialogue de confirmation → `DeleteSpot` → `context.go(Routes.profile)`.

## 3. Fichiers à créer
```
lib/features/spot/domain/usecases/{create_spot,update_spot,delete_spot}.dart
lib/features/spot/data/repositories/spot_repository_impl.dart      (create / update)
lib/features/spot/presentation/spot_providers.dart                 (providers des use cases)
lib/features/spot_editor/presentation/controllers/{spot_editor_controller,spot_submit_controller,location_picker_controller}.dart
lib/features/spot_editor/presentation/pages/spot_editor_page.dart
lib/features/spot_editor/presentation/widgets/{title_field,description_field,category_selector,tags_input,photos_section,location_section,address_search_field,submit_spot_button,delete_spot_button}.dart
lib/features/spot_editor/presentation/spot_field_validators.dart
functions/src/spots.ts                                             (onSpotWritten)
test/features/spot/domain/usecases/{create_spot_test,update_spot_test}.dart
test/features/spot/data/repositories/spot_repository_impl_write_test.dart
test/features/spot_editor/presentation/controllers/{spot_editor_controller_test,spot_submit_controller_test,location_picker_controller_test}.dart
test/features/spot_editor/presentation/pages/spot_editor_page_test.dart
```
Remplacer les placeholders `/spot/new` et `/spot/:id/edit` dans `app_router.dart`.

## 4. Backend
- Règles `firestore.rules` : compléter le bloc `match /spots/{spotId}` avec `allow create` et `allow update` de `references/firestore-rules.md` (ajouter `'videoUrl'` aux clés autorisées).
- Function `onSpotWritten` (`onDocumentWritten('spots/{spotId}')`) : création → `users/{authorId}.spotsCount + 1` ; suppression → `- 1` et suppression des fichiers `spots/{authorId}/{spotId}/` dans Storage.
- Index : `authorId ASC, createdAt DESC` (déjà déclaré en F13).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `editorCreateTitle` | Nouveau spot | New spot |
| `editorEditTitle` | Modifier le spot | Edit spot |
| `editorTitle` | Titre | Title |
| `editorDescription` | Description | Description |
| `editorCategory` | Catégorie | Category |
| `editorTags` | Tags | Tags |
| `editorTagsHint` | Ajouter un tag puis Entrée | Add a tag then press Enter |
| `editorPhotos` | Photos | Photos |
| `editorAnnotateHint` | Touchez une photo pour l'annoter | Tap a photo to annotate it |
| `editorLocation` | Localisation | Location |
| `editorUseMyPosition` | Utiliser ma position | Use my position |
| `editorSearchAddress` | Rechercher une adresse | Search an address |
| `editorPublish` | Publier | Publish |
| `editorSaveChanges` | Enregistrer les modifications | Save changes |
| `editorPublished` | Spot publié | Spot published |
| `editorDeleteConfirm` | Supprimer définitivement ce spot ? | Delete this spot permanently? |
| `editorDiscardConfirm` | Abandonner les modifications ? | Discard changes? |

## 6. Étapes (1 commit chacune)
1. `CreateSpot`, `UpdateSpot`, `DeleteSpot` + tests → `feat(spot): add create, update and delete use cases`
2. `create` / `update` en ligne dans `SpotRepositoryImpl` (upload + Firestore + Drift) + tests → `feat(spot): implement online spot creation with photo upload`
3. Règles `spots` create/update + Function `onSpotWritten` → `feat(functions): count user spots and clean storage on delete`
4. `SpotEditorController` + `SpotSubmitController` + tests → `feat(spot_editor): add editor and submit controllers`
5. `SpotEditorPage` + champs texte, catégorie, tags avec validation temps réel → `feat(spot_editor): add spot form with live validation`
6. `PhotosSection` (capture, prévisualisation, annotation) → `feat(spot_editor): add photo capture and annotation to form`
7. `LocationPickerController` + `LocationSection` + `AddressSearchField` + tests → `feat(spot_editor): add gps and address search location`
8. Édition et suppression d'un spot existant → `feat(spot_editor): support editing and deleting a spot`
9. Test widget du formulaire → `test(spot_editor): cover form validation and submit`

## 7. Critères d'acceptation
- [ ] Erreurs affichées dès la saisie (`AutovalidateMode.onUserInteraction`), mêmes règles que le use case.
- [ ] « Publier » désactivé tant que titre, au moins 1 photo et la localisation ne sont pas valides.
- [ ] Après publication : retour sur la fiche du nouveau spot, visible dans le feed et dans « Mes spots ».
- [ ] Quitter avec des modifications non enregistrées demande confirmation (`PopScope`).
- [ ] Mise en page en deux colonnes sur tablette (champs à gauche, photos + localisation à droite).
- [ ] Aucune clé d'API dans le client (géocodage via F30).

## 8. Tests attendus
- `create_spot_test.dart` : `'rejects a title shorter than 3 characters without calling repository'`, `'rejects a draft without photo'`, `'rejects a draft without location'`, `'delegates a valid draft with trimmed title'`.
- `update_spot_test.dart` : `'requires an id'`.
- `spot_repository_impl_write_test.dart` : `'create uploads photos then writes the document with geohash'`, `'create maps storage failure to Failure'`.
- `spot_editor_controller_test.dart` : `'loads existing spot in edit mode'`, `'addTag ignores duplicates and respects max'`.
- `spot_submit_controller_test.dart` : `'emits loading then success with spot id'`, `'emits failure on validation error'`.
- `location_picker_controller_test.dart` : `'debounces search queries'`, `'use current position fills address from reverse geocoding'`.
- `spot_editor_page_test.dart` : `'shows title error and disables submit for a 2 character title'`, `'enables submit when the form is valid'`, `'navigates to spot detail after success'`.

## 9. Questions de soutenance probables
- Comment la même règle de validation sert-elle au formulaire et au use case ?
- Pourquoi l'id du spot est-il généré côté client ?
- Décrivez le parcours d'une photo, de la capture jusqu'à Firestore.
