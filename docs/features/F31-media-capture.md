# F31 — Capture photo, compression et upload

> **Enablers** : F01, F02 · **Débloque** : F32 (puis F33) · **Branche** : `feature/f31-media-capture`
> **Skills à lire** : `media-annotation` (§Capture, §Export, §Upload), `offline-sync` (§Photos capturées hors ligne), `testing`

## 1. Objectif & exigences du sujet
Prendre une photo avec l'appareil ou la choisir dans la galerie, la prévisualiser, la stocker de façon durable sur le téléphone (pour l'offline), la compresser, générer une miniature et l'uploader dans Firebase Storage.
Exigences couvertes : §2.4 « Prise de photo directe via l'appareil ou sélection depuis la galerie avec prévisualisation » ; §2.6 « Prise de photo d'un spot en mode offline avec stockage local temporaire » ; grille §4 « Formulaire de création complet avec capture photo ».

## 2. Contrats
**Consommés** : `Result`, `Failure`, `uuidProvider` (F01), `firebaseStorageProvider` (F01), `AppErrorView` (F02).

**Fournis** (`lib/features/media/`) :
```dart
// domain/entities/local_photo.dart
@freezed
abstract class LocalPhoto with _$LocalPhoto {
  const factory LocalPhoto({required String path, required int width, required int height}) = _LocalPhoto;
}
enum PhotoSource { camera, gallery }

// domain/repositories/media_repository.dart
abstract interface class MediaRepository {
  /// Capture ou sélection, copie dans <documents>/pending_photos/<uuid>.jpg. PermissionFailure si refus. Success(null) si annulé.
  Future<Result<LocalPhoto?>> pick(PhotoSource source);
  Future<Result<List<LocalPhoto>>> pickMultiple({required int max});
  Future<Result<LocalPhoto?>> retrieveLostPhoto();               // Android : activité tuée pendant la capture
  /// Ré-encode en JPEG qualité 85, largeur max 1600 px (Isolate.run).
  Future<Result<LocalPhoto>> compress(LocalPhoto photo);
  /// Miniature JPEG 400 px de large (Isolate.run).
  Future<Result<LocalPhoto>> thumbnail(LocalPhoto photo);
  Future<void> deleteLocal(String path);
}

// domain/repositories/photo_upload_repository.dart
abstract interface class PhotoUploadRepository {
  /// Upload vers storagePath (ex. spots/<uid>/<spotId>/0.jpg), contentType image/jpeg ; retourne l'URL.
  Stream<UploadProgress> upload({required String localPath, required String storagePath});
}
sealed class UploadProgress { const UploadProgress(); }
final class UploadRunning extends UploadProgress { const UploadRunning(this.fraction); final double fraction; }
final class UploadDone extends UploadProgress { const UploadDone(this.url); final String url; }
final class UploadFailed extends UploadProgress { const UploadFailed(this.failure); final Failure failure; }
```
- Data : `ImagePickerDataSource` (`image_picker`, `maxWidth: 2048`, `imageQuality: 85`), `ImageCodecDataSource` (package `image`, encodage dans `Isolate.run`), `LocalFilesDataSource` (`path_provider`, dossier `pending_photos`), `StorageUploadDataSource` (`putFile` + `snapshotEvents` + `getDownloadURL`).
- Use cases : `PickPhoto` (pick puis compress), `PreparePhotosForUpload` (compress + thumbnail), `UploadPhoto`.
- Providers (`presentation/media_providers.dart`) : `mediaRepositoryProvider`, `photoUploadRepositoryProvider`, `pickPhotoProvider`, `uploadPhotoProvider`.
- Widgets réutilisables (`presentation/widgets/`) :
  - **`PhotoSourceSheet.show(context)`** → `Future<PhotoSource?>` (bottom sheet Caméra / Galerie) ;
  - **`PhotoThumbnailStrip({required List<String> paths, required void Function(int) onRemove, required void Function(int) onTap, required VoidCallback onAdd, int max = 6})`** : liste horizontale de `Image.file` (`cacheWidth` 300), bouton « + » ;
  - **`PhotoPreviewPage({required String path})`** : aperçu plein écran avant validation ;
  - **`PermissionDeniedView({required String message})`** : texte + bouton « Ouvrir les réglages » (`openAppSettings()` de `permission_handler`).

## 3. Fichiers à créer
```
lib/features/media/domain/entities/local_photo.dart
lib/features/media/domain/repositories/{media_repository,photo_upload_repository}.dart
lib/features/media/domain/usecases/{pick_photo,prepare_photos_for_upload,upload_photo}.dart
lib/features/media/data/datasources/{image_picker_data_source,image_codec_data_source,local_files_data_source,storage_upload_data_source}.dart
lib/features/media/data/repositories/{media_repository_impl,photo_upload_repository_impl}.dart
lib/features/media/presentation/media_providers.dart
lib/features/media/presentation/widgets/{photo_source_sheet,photo_thumbnail_strip,permission_denied_view}.dart
lib/features/media/presentation/pages/photo_preview_page.dart
test/features/media/domain/usecases/{pick_photo_test,prepare_photos_for_upload_test}.dart
test/features/media/data/repositories/{media_repository_impl_test,photo_upload_repository_impl_test}.dart
test/features/media/presentation/widgets/photo_thumbnail_strip_test.dart
```
Ajouter `permission_handler` aux dépendances.

## 4. Backend
- Storage : `spots/{uid}/{spotId}/{n}.jpg` et `spots/{uid}/{spotId}/thumb.jpg`. Ajouter le bloc `match /spots/{uid}/{spotId}/{file}` de `references/firestore-rules.md` dans `storage.rules` (images < 5 Mo, écriture par le propriétaire).
- Permissions : `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` FR/EN (iOS) ; rien de plus côté Android avec `image_picker`.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `mediaCamera` | Prendre une photo | Take a photo |
| `mediaGallery` | Choisir dans la galerie | Choose from gallery |
| `mediaAddPhoto` | Ajouter une photo | Add a photo |
| `mediaRemovePhoto` | Retirer la photo | Remove photo |
| `mediaCameraDenied` | L'accès à l'appareil photo est refusé | Camera access is denied |
| `mediaGalleryDenied` | L'accès aux photos est refusé | Photo access is denied |
| `mediaOpenSettings` | Ouvrir les réglages | Open settings |
| `mediaUploading` | Envoi des photos… {percent} % | Uploading photos… {percent}% |

## 6. Étapes (1 commit chacune)
1. Domain (entités, interfaces, `UploadProgress`, use cases) + tests → `feat(media): add media domain`
2. Picker + copie durable dans `pending_photos` + `retrieveLostPhoto` + tests → `feat(media): pick photos and persist them locally`
3. Compression et miniature dans un isolate + tests → `feat(media): compress photos and build thumbnails off the ui thread`
4. Upload Storage avec progression + règles Storage + tests → `feat(media): upload photos to firebase storage`
5. Widgets (`PhotoSourceSheet`, `PhotoThumbnailStrip`, `PhotoPreviewPage`, `PermissionDeniedView`) + test → `feat(media): add photo picking widgets`

## 7. Critères d'acceptation
- [ ] Testé sur **appareil physique** (caméra) Android et iOS.
- [ ] Les fichiers sont copiés hors du dossier temporaire (survivent à un redémarrage de l'app).
- [ ] Compression hors thread UI (`Isolate.run`) : pas de saccade pendant l'encodage.
- [ ] Refus de permission → `PermissionDeniedView`, jamais un crash.

## 8. Tests attendus
- `pick_photo_test.dart` : `'returns null when user cancels'`, `'compresses the picked photo'`, `'propagates PermissionFailure'`.
- `prepare_photos_for_upload_test.dart` : `'creates a thumbnail for the first photo'`.
- `media_repository_impl_test.dart` (datasources mockées, dossier temporaire de test) : `'copies picked file into pending_photos'`.
- `photo_upload_repository_impl_test.dart` : `'emits running then done with url'`, `'emits failed on storage exception'`.
- `photo_thumbnail_strip_test.dart` : `'hides add button when max photos reached'`, `'calls onRemove with index'`.

## 9. Questions de soutenance probables
- Pourquoi copier la photo dans le dossier documents de l'app ?
- Pourquoi la compression se fait-elle dans un isolate ?
- Comment l'utilisateur est-il guidé quand il refuse l'accès à la caméra ?
