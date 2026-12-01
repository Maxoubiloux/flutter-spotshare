---
name: architecture
description: Clean Architecture feature-first de SpotShare (presentation / domain / data + repository pattern). À lire avant de créer ou modifier une feature, un use case, un repository, un DTO, un mapper ou une datasource, ou pour décider où placer un fichier.
---

# Architecture SpotShare

## Principe
Feature-first, puis couches à l'intérieur de chaque feature. Les dépendances pointent **vers le domain** :

```
presentation ──► domain ◄── data
   (widgets,        (entités,      (DTO, mappers,
   controllers)     use cases,     datasources,
                    contrats repo) repo impl)
```

| Couche | Contient | Peut importer | Ne doit JAMAIS importer |
|---|---|---|---|
| `domain/` | entités freezed, value objects, `abstract interface class XRepository`, use cases | `core/error`, `core/utils` (Dart pur), freezed_annotation | `package:flutter/*`, `cloud_firestore`, `firebase_*`, `drift`, `data/`, `presentation/` |
| `data/` | DTO (`fromJson`/`toJson`), mappers, datasources remote/local, `XRepositoryImpl` | `domain/`, Firebase, Drift, `core/` | `presentation/` |
| `presentation/` | pages, widgets, controllers (Notifier), providers d'UI | `domain/`, `core/`, et `data/` **uniquement dans le fichier `*_providers.dart` de câblage DI** | datasources directement depuis un widget |

Vérification rapide des violations :
```bash
grep -rnE "package:(flutter|cloud_firestore|firebase_|drift)" lib/features/*/domain
grep -rn "/data/" lib/features/*/presentation --include=*.dart | grep -v _providers.dart
```

## Arborescence détaillée
Voir [references/folder-structure.md](references/folder-structure.md).

## Flux type (ex. « liker un spot »)
1. `LikeButton` (ConsumerWidget) → `ref.read(spotLikeControllerProvider(spotId).notifier).toggle()`
2. `SpotLikeController` (Notifier) → mise à jour optimiste de l'état → appel `ToggleLike` (use case)
3. `ToggleLike.call(spotId)` → `SocialRepository.toggleLike(...)` (interface du domain)
4. `SocialRepositoryImpl` → si en ligne : Firestore ; sinon : outbox Drift → retourne `Result<void>`
5. En cas d'échec, le controller fait un rollback et expose l'erreur (snackbar via `ref.listen`).

## Gestion des erreurs : `Result` + `Failure`
- Les datasources **lèvent** des exceptions techniques (`FirebaseException`, `SocketException`...).
- Le repository impl les **attrape** et les convertit en `Failure` du domain (`NetworkFailure`, `PermissionFailure`, `NotFoundFailure`, `ValidationFailure`, `UnknownFailure`).
- Les use cases retournent `Future<Result<T>>` ou `Stream<T>`.
- Le controller convertit un `Failure` en `AsyncError` ou en message l10n.

Code de base : [templates/core_result.dart.tmpl](templates/core_result.dart.tmpl). Variantes `Success` / `Err` (pas `Error`, qui masquerait `dart:core`).

## Use cases
- Une classe = une action métier, avec une méthode `call` (callable class) : `final spots = await getNearbySpots(center, radiusKm: 5);`
- Valident les règles métier (ex. note entre 1 et 5, titre 3 à 80 caractères) **avant** d'appeler le repository.
- Pas de use case « passe-plat » inutile pour la lecture d'un simple stream : un `watchX` direct du repository est acceptable s'il est documenté. Les écritures passent **toujours** par un use case.

## Value objects
Pour les champs avec invariants : `SpotTitle`, `Rating` (1..5), `GeoPoint` (lat/lng bornés), `Email`. Constructeur `factory` qui valide et retourne un `Result`, ou lève `ValidationFailure`. Réutilisés par les validateurs de formulaires (une seule source de vérité).

## Injection de dépendances (Riverpod)
Chaque feature a un `presentation/<feature>_providers.dart` qui câble :
```dart
final spotRemoteDataSourceProvider = Provider<SpotRemoteDataSource>(
  (ref) => SpotRemoteDataSource(ref.watch(firestoreProvider)),
);
final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => SpotRepositoryImpl(
    remote: ref.watch(spotRemoteDataSourceProvider),
    local: ref.watch(spotLocalDataSourceProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  ),
);
final getNearbySpotsProvider = Provider((ref) => GetNearbySpots(ref.watch(spotRepositoryProvider)));
```
Les tests overrident `spotRepositoryProvider` avec un mock : c'est tout l'intérêt de l'abstraction.

## Templates
Dans `templates/feature/` (fichiers `.dart.tmpl`, ignorés par l'analyzer) : entity, repository (contrat + impl), use case, DTO + mapper, datasource, controller, page, test. Les copier et remplacer `Spot`/`spot` par le nom de la feature (voir `/new-feature`).

## Checklist avant PR
- [ ] Aucun import interdit dans `domain/`
- [ ] Chaque écriture passe par un use case testé
- [ ] Le repository impl convertit toutes les exceptions en `Failure`
- [ ] Les DTO ne fuient pas hors de `data/` (le mapper est appelé dans le repository)
- [ ] Les providers de câblage sont dans `<feature>_providers.dart`
