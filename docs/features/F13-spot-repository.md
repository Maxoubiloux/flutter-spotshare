# F13 — Repository Spot réel (Firestore + cache Drift)

> **Enablers** : F04, F05 · **Débloque** : F17, F33 (puis F34) · **Branche** : `feature/f13-spot-repository`
> **Skills à lire** : `architecture` (+ `templates/feature/data.dart.tmpl`), `offline-sync`, `firebase-backend` (+ `data-model.md`), `maps-geoloc` (§Proximité), `testing`

## 1. Objectif & exigences du sujet
Remplacer `FakeSpotRepository` par l'implémentation réelle **côté lecture** : Firestore en temps réel recopié dans Drift, l'UI lisant toujours Drift. Les écritures `create`/`update` sont livrées en F33 et rendues offline-first en F34.
Exigences couvertes : §2.6 « Cache de consultation » et « navigation continue en l'absence de réseau » ; §4.2 Firestore temps réel ; grille §4 « Persistance hors-ligne des spots » ; §3.2 Data Layer (DTO, mappers, datasources remote/local).

## 2. Contrats
**Consommés** : `SpotRepository`, `Spot`, `SpotCategory` (F05), `SpotDao`, `appDatabaseProvider` (F04), `firestoreProvider`, `connectivityServiceProvider`, `haversineKm` (F01).

**Fournis** :
- `SpotDto` (`json_serializable`) : champs du document `spots/{id}` de `data-model.md`, dont `geo: GeoDto { String geohash; GeoPoint geopoint; }`. Convertisseurs `TimestampConverter` et `GeoPointConverter` dans `lib/features/spot/data/dtos/firestore_converters.dart`.
- Mappers (`lib/features/spot/data/mappers/spot_mapper.dart`) :
  - `SpotDto.toEntity()`, `SpotDto.toCompanion(DateTime cachedAt)`,
  - `SpotRow.toEntity()`,
  - `Spot.toCompanion(DateTime cachedAt)` (utilisé par F33/F34).
- `SpotRemoteDataSource` (`FirebaseFirestore` injecté) :
  ```dart
  Stream<List<SpotDto>> watchLatest({required int limit, String? category});
  Stream<SpotDto?> watchById(String id);
  Stream<List<SpotDto>> watchByAuthor(String authorId);
  Future<List<SpotDto>> fetchWithin({required double lat, required double lng, required double radiusKm}); // geoflutterfire_plus
  Future<void> delete(String id);
  ```
- `SpotRepositoryImpl implements SpotRepository` (`remote`, `local: SpotDao`, `connectivity`, `clock`) :
  - `watchFeed` / `watchSpot` / `watchByAuthor` : retournent **le stream Drift** mappé en entités ; à l'écoute (`StreamController` avec `onListen`/`onCancel`), ouvrent l'abonnement Firestore correspondant qui fait `local.upsertAll(...)` à chaque snapshot ; les erreurs Firestore sont avalées (le cache reste affiché).
  - `getNearby` : en ligne → `remote.fetchWithin` + upsert dans Drift ; hors ligne ou erreur → `local.getAll()` filtré par `haversineKm`. Résultat trié par distance croissante.
  - `delete` : Firestore puis Drift ; `FirebaseException` → `Failure` (`permission-denied` → `PermissionFailure`, `unavailable` → `NetworkFailure`, autre → `UnknownFailure`).
  - `create` / `update` : `return const Err(UnknownFailure('not-implemented'))` avec un commentaire `// F33`.
- `spotRepositoryProvider` (F05) **pointe désormais sur `SpotRepositoryImpl`**. `FakeSpotRepository` reste dans le code pour les tests et la démo hors Firebase.

## 3. Fichiers à créer
```
lib/features/spot/data/dtos/spot_dto.dart
lib/features/spot/data/dtos/geo_dto.dart
lib/features/spot/data/dtos/firestore_converters.dart
lib/features/spot/data/mappers/spot_mapper.dart
lib/features/spot/data/datasources/spot_remote_data_source.dart
lib/features/spot/data/repositories/spot_repository_impl.dart
lib/features/spot/presentation/spot_providers.dart          (modifier le câblage)
test/features/spot/data/mappers/spot_mapper_test.dart
test/features/spot/data/datasources/spot_remote_data_source_test.dart
test/features/spot/data/repositories/spot_repository_impl_test.dart
```

## 4. Backend
- Collection `spots` (lecture). Index composites dans `firestore.indexes.json` : `spots(category ASC, createdAt DESC)`, `spots(authorId ASC, createdAt DESC)`.
- Ajouter dans `firestore.rules` le bloc `match /spots/{spotId}` avec **uniquement** `allow read: if signedIn();` et `allow delete` propriétaire (création/mise à jour ajoutées en F33).
- Script de seed pour l'émulateur : `tool/seed_emulator.dart` ou export `emulator-data/` avec les 12 spots du fake (pour la démo et les tests manuels).

## 5. Clés ARB
Aucune.

## 6. Étapes (1 commit chacune)
1. DTO, convertisseurs, mappers + tests → `feat(spot): add spot dto and mappers`
2. `SpotRemoteDataSource` + tests (`fake_cloud_firestore`) → `feat(spot): add firestore spot data source`
3. `SpotRepositoryImpl` lecture (feed, spot, auteur) + tests → `feat(spot): implement cached spot repository reads`
4. `getNearby` en ligne / hors ligne + tests → `feat(spot): add nearby spots query with offline fallback`
5. `delete`, règles de lecture, index, seed, câblage du provider → `feat(spot): wire firestore spot repository`

## 7. Critères d'acceptation
- [ ] Mode avion : le feed et les fiches déjà consultés s'affichent toujours.
- [ ] Un spot créé depuis la console Firestore apparaît dans le feed sans relancer l'app.
- [ ] Les DTO ne sortent jamais de `data/` (le mapper est appelé dans le repository).
- [ ] Aucune exception Firebase ne remonte jusqu'à la présentation.

## 8. Tests attendus
- `spot_mapper_test.dart` : `'dto to entity maps geo and category'`, `'unknown category falls back to other'`, `'row to entity decodes photo lists'`.
- `spot_remote_data_source_test.dart` : `'watchLatest orders by createdAt desc and limits'`, `'watchLatest filters by category'`.
- `spot_repository_impl_test.dart` (Drift mémoire + `FakeFirebaseFirestore` + connectivité mockée) : `'watchFeed emits cached spots then remote updates'`, `'watchFeed keeps cache when firestore fails'`, `'getNearby uses local haversine filter when offline'`, `'delete maps permission-denied to PermissionFailure'`.

## 9. Questions de soutenance probables
- Expliquez le trajet d'un spot de Firestore jusqu'à l'écran.
- Pourquoi `upsertAll` ne doit-il jamais écraser une ligne `isPendingSync` ?
- Comment fonctionne une requête de proximité par geohash ?
