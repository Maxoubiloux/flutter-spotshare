# F05 — Contrat Spot (entité, repository, fake)

> **Enablers** : F01 · **Débloque** : F13, F14, F15, F16, F20, F21 · **Branche** : `feature/f05-spot-contract`
> **Skills à lire** : `architecture` (+ `templates/feature/domain.dart.tmpl`), `riverpod-state`, `firebase-backend/references/data-model.md`

## 1. Objectif & exigences du sujet
Définir le **noyau partagé** `lib/features/spot/` : l'entité `Spot`, l'interface `SpotRepository` et une implémentation factice en mémoire. Les features d'affichage (feed, fiche, carte, dashboard) peuvent ainsi être développées sans attendre le vrai repository (F13).
Exigences couvertes : Domain Layer (entities, value objects), Repository Pattern avec abstraction totale des sources (§3.2).

## 2. Contrats fournis

### Entités (`lib/features/spot/domain/entities/`)
```dart
enum SpotCategory { cafe, viewpoint, streetArt, restaurant, park, other }

@freezed
abstract class Spot with _$Spot {
  const factory Spot({
    required String id,
    required String authorId,
    required String authorName,
    required String title,
    required String description,
    required SpotCategory category,
    required double lat,
    required double lng,
    required String address,
    @Default(<String>[]) List<String> tags,
    @Default(<String>[]) List<String> photoUrls,
    @Default(<String>[]) List<String> localPhotoPaths, // photos pas encore uploadées
    String? thumbUrl,
    String? videoUrl,                                    // vidéo courte optionnelle (feed)
    @Default(0) double ratingAvg,
    @Default(0) int ratingCount,
    @Default(0) int likesCount,
    @Default(0) int commentsCount,
    required DateTime createdAt,
    DateTime? updatedAt,
    @Default(false) bool isPendingSync,
  }) = _Spot;
}

@freezed
abstract class SpotDraft with _$SpotDraft {
  const factory SpotDraft({
    String? id,                      // null = création ; non null = édition
    @Default('') String title,
    @Default('') String description,
    @Default(SpotCategory.other) SpotCategory category,
    @Default(<String>[]) List<String> tags,
    @Default('') String address,
    double? lat,
    double? lng,
    @Default(<String>[]) List<String> localPhotoPaths, // nouvelles photos (fichiers locaux)
    @Default(<String>[]) List<String> photoUrls,       // photos déjà en ligne (édition)
  }) = _SpotDraft;
}
```
`Spot` expose aussi un getter `GeoPosition get position => GeoPosition(lat, lng);` (nécessite `const Spot._();`).

### Règles métier (`lib/features/spot/domain/value_objects/spot_rules.dart`)
Fonctions pures, réutilisées par le use case **et** par les validateurs du formulaire (F33) :
```dart
abstract final class SpotRules {
  static const titleMin = 3, titleMax = 80, descriptionMax = 2000, tagsMax = 10, photosMin = 1, photosMax = 6;
  static ValidationFailure? validateTitle(String v);        // 'title-length'
  static ValidationFailure? validateDescription(String v);  // 'description-length'
  static ValidationFailure? validateTags(List<String> v);   // 'tags-count'
  static ValidationFailure? validatePhotos(int count);      // 'photos-count'
  static ValidationFailure? validateLocation(double? lat, double? lng); // 'location-required'
  static ValidationFailure? validateDraft(SpotDraft d);     // première erreur trouvée ou null
}
```

### Interface (`lib/features/spot/domain/repositories/spot_repository.dart`)
```dart
abstract interface class SpotRepository {
  /// Derniers spots, du plus récent au plus ancien. Le feed augmente `limit` pour paginer.
  Stream<List<Spot>> watchFeed({required int limit, SpotCategory? category});
  Stream<Spot?> watchSpot(String id);
  Stream<List<Spot>> watchByAuthor(String authorId);
  Future<Result<List<Spot>>> getNearby({required GeoPosition center, required double radiusKm});
  Future<Result<Spot>> create(SpotDraft draft);
  Future<Result<Spot>> update(SpotDraft draft);
  Future<Result<void>> delete(String id);
}
```

### Fake (`lib/features/spot/data/repositories/fake_spot_repository.dart`)
- 12 spots de démonstration (2 par catégorie, autour de Paris, images `https://picsum.photos/seed/<id>/1080/1920`, un spot avec `videoUrl` d'exemple).
- Stockage dans une `Map<String, Spot>` + `StreamController<void>.broadcast()` pour réémettre à chaque écriture.
- `getNearby` filtre avec `haversineKm` (F01).
- `create` / `update` génèrent un id uuid, mettent `photoUrls = localPhotoPaths` (pas d'upload) et réémettent.
- Seed exporté aussi dans `test/helpers/fixtures.dart` (`fakeSpot`, `fakeSpots`).

### Providers (`lib/features/spot/presentation/spot_providers.dart`)
```dart
final spotRepositoryProvider = Provider<SpotRepository>((ref) => FakeSpotRepository()); // remplacé en F13
final spotProvider = StreamProvider.autoDispose.family<Spot?, String>(
  (ref, id) => ref.watch(spotRepositoryProvider).watchSpot(id),
);
final spotsByAuthorProvider = StreamProvider.autoDispose.family<List<Spot>, String>(
  (ref, uid) => ref.watch(spotRepositoryProvider).watchByAuthor(uid),
);
```

### Widgets partagés (`lib/features/spot/presentation/widgets/`)
- `SpotImage({required String? url, String? localPath, required double width, BoxFit fit})` : `Image.file` si `localPath`, sinon `CachedNetworkImage` avec `memCacheWidth: (width * devicePixelRatio).round()`, placeholder et `errorWidget`.
- `CategoryChip({required SpotCategory category})` + `extension SpotCategoryL10n on SpotCategory { String label(BuildContext); IconData get icon; }`.
- `spotHeroTag(String source, String spotId)` → `'$source-spot-$spotId-photo-0'` dans `lib/features/spot/presentation/hero_tags.dart` (tags uniques par écran : sources `feed`, `map`, `grid`, `fav`).

## 3. Fichiers à créer
```
lib/features/spot/domain/entities/spot.dart
lib/features/spot/domain/entities/spot_draft.dart
lib/features/spot/domain/entities/spot_category.dart
lib/features/spot/domain/value_objects/spot_rules.dart
lib/features/spot/domain/repositories/spot_repository.dart
lib/features/spot/data/repositories/fake_spot_repository.dart
lib/features/spot/presentation/spot_providers.dart
lib/features/spot/presentation/hero_tags.dart
lib/features/spot/presentation/widgets/spot_image.dart
lib/features/spot/presentation/widgets/category_chip.dart
test/features/spot/domain/value_objects/spot_rules_test.dart
test/features/spot/data/repositories/fake_spot_repository_test.dart
test/features/spot/presentation/widgets/category_chip_test.dart
test/helpers/fixtures.dart   (compléter)
test/helpers/mocks.dart      (ajouter MockSpotRepository)
```

## 4. Backend
Aucun (le modèle Firestore est implémenté en F13, voir `data-model.md`).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `spotCategoryCafe` | Café | Coffee shop |
| `spotCategoryViewpoint` | Point de vue | Viewpoint |
| `spotCategoryStreetArt` | Street art | Street art |
| `spotCategoryRestaurant` | Restaurant | Restaurant |
| `spotCategoryPark` | Parc | Park |
| `spotCategoryOther` | Autre | Other |
| `spotPendingSync` | En attente de synchronisation | Waiting to sync |
| `validationTitleLength` | Le titre doit contenir entre 3 et 80 caractères | Title must be 3 to 80 characters |
| `validationDescriptionLength` | 2000 caractères maximum | 2000 characters maximum |
| `validationTagsCount` | 10 tags maximum | 10 tags maximum |
| `validationPhotosCount` | Ajoutez entre 1 et 6 photos | Add 1 to 6 photos |
| `validationLocationRequired` | Choisissez une localisation | Choose a location |

## 6. Étapes (1 commit chacune)
1. Entités `Spot`, `SpotDraft`, `SpotCategory` + `/gen` → `feat(spot): add spot entities`
2. `SpotRules` + tests → `feat(spot): add spot business rules`
3. `SpotRepository` + `FakeSpotRepository` + tests + fixtures/mocks → `feat(spot): add spot repository contract and in-memory fake`
4. Providers, `SpotImage`, `CategoryChip`, hero tags, clés ARB → `feat(spot): add shared spot providers and widgets`

## 7. Critères d'acceptation
- [ ] `lib/features/spot/domain` n'importe ni Flutter, ni Firebase, ni Drift.
- [ ] Remplacer le fake par une autre implémentation ne demande de modifier **que** `spotRepositoryProvider`.
- [ ] Les messages `ValidationFailure` correspondent aux clés ARB `validation*` (mapping dans `failure_l10n.dart` de F02, à compléter ici).

## 8. Tests attendus
- `spot_rules_test.dart` : `'rejects a title shorter than 3 characters'`, `'rejects more than 10 tags'`, `'rejects 0 and 7 photos'`, `'validateDraft returns null for a valid draft'`.
- `fake_spot_repository_test.dart` : `'watchFeed emits newest first and respects limit'`, `'create emits the new spot in watchFeed'`, `'getNearby filters by radius'`.
- `category_chip_test.dart` : `'shows the localized category label'`.

## 9. Questions de soutenance probables
- Pourquoi le domain ne connaît-il pas Firestore ? Que change le fake pour l'équipe ?
- Pourquoi `SpotRules` est-il utilisé à la fois par le use case et par le formulaire ?
- Pourquoi les tags Hero contiennent-ils une « source » ?
