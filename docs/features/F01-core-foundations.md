# F01 — Fondations `core`

> **Enablers** : F00 · **Débloque** : F03, F05, F30, F31 · **Branche** : `feature/f01-core-foundations`
> **Skills à lire** : `architecture` (+ `templates/core_result.dart.tmpl`), `riverpod-state`, `offline-sync` (§Connectivité)

## 1. Objectif & exigences du sujet
Poser les briques techniques partagées par toutes les features : gestion d'erreurs explicite, injection de dépendances Riverpod, détection du réseau, utilitaires purs.
Exigences couvertes : architecture en couches et Repository Pattern (§3.2), états d'erreur explicites (§3.2), réseau pour le mode offline (§2.6).

## 2. Contrats fournis
| Élément | Fichier | Signature |
|---|---|---|
| `Failure` (sealed) + `NetworkFailure`, `PermissionFailure`, `NotFoundFailure`, `ValidationFailure(message, {field})`, `AuthFailure`, `UnknownFailure` | `lib/core/error/failure.dart` | copie du template `core_result.dart.tmpl` |
| `Result<T>` (sealed) + `Success<T>`, `Err<T>`, méthode `fold` | `lib/core/error/result.dart` | idem |
| `unwrap<T>(Result<T>)` | `lib/core/error/result.dart` | retourne la valeur ou `throw failure` (utilisé dans les `AsyncNotifier`) |
| `firebaseAuthProvider`, `firestoreProvider`, `firebaseStorageProvider`, `firebaseFunctionsProvider` | `lib/core/di/firebase_providers.dart` | `Provider<FirebaseAuth>` … ; Functions = `FirebaseFunctions.instanceFor(region: 'europe-west1')` |
| `sharedPreferencesProvider` | `lib/core/di/core_providers.dart` | `Provider<SharedPreferences>((ref) => throw UnimplementedError())`, **overridé dans `main.dart`** après `await SharedPreferences.getInstance()` |
| `uuidProvider`, `clockProvider` | `lib/core/di/core_providers.dart` | `Provider<Uuid>`, `Provider<DateTime Function()>` (testabilité) |
| `ConnectivityService` | `lib/core/network/connectivity_service.dart` | `Future<bool> get isOnline` ; `Stream<bool> get onlineChanges` |
| `connectivityServiceProvider`, `isOnlineProvider` | `lib/core/network/connectivity_providers.dart` | `Provider<ConnectivityService>`, `StreamProvider<bool>` (non autoDispose) |
| `GeoPosition` | `lib/core/utils/geo.dart` | `class GeoPosition { const GeoPosition(this.lat, this.lng); final double lat, lng; }` + `double haversineKm(GeoPosition a, GeoPosition b)` |
| `Debouncer` | `lib/core/utils/debouncer.dart` | `Debouncer(Duration)`, `run(void Function())`, `dispose()` |

`ConnectivityService.isOnline` : `connectivity_plus` indique le type de réseau, puis un vrai test d'accès (`InternetAddress.lookup('firestore.googleapis.com')` avec `timeout(3 s)`). `onlineChanges` = `onConnectivityChanged.asyncMap((_) => isOnline).distinct()`, précédé de la valeur initiale.

`lib/core/error`, `lib/core/utils/geo.dart` et `debouncer.dart` sont en **Dart pur** (utilisables dans le domain). `ConnectivityService` est dans `core/network` (non importé par le domain).

## 3. Fichiers à créer
```
lib/core/error/failure.dart
lib/core/error/result.dart
lib/core/di/firebase_providers.dart
lib/core/di/core_providers.dart
lib/core/network/connectivity_service.dart
lib/core/network/connectivity_providers.dart
lib/core/utils/geo.dart
lib/core/utils/debouncer.dart
test/core/error/result_test.dart
test/core/network/connectivity_service_test.dart
test/core/utils/geo_test.dart
test/core/utils/debouncer_test.dart
```
Modifier `lib/main.dart` : `final prefs = await SharedPreferences.getInstance();` puis `ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)], ...)`.

Pour tester `ConnectivityService`, injecter dans son constructeur : `Connectivity connectivity` et `Future<bool> Function() probe` (le lookup DNS), avec valeurs par défaut réelles.

## 4. Backend
Aucun.

## 5. Clés ARB
Aucune (les messages d'erreur sont traduits en F02).

## 6. Étapes (1 commit chacune)
1. `Failure` + `Result` + `unwrap` + tests → `feat(core): add result and failure types`
2. Providers Firebase et core, override prefs dans `main.dart` → `feat(core): add dependency injection providers`
3. `ConnectivityService` + providers + tests → `feat(core): add connectivity service with real reachability check`
4. `GeoPosition`, `haversineKm`, `Debouncer` + tests → `feat(core): add geo and debounce utilities`

## 7. Critères d'acceptation
- [ ] `Result` utilisé uniquement via `switch` exhaustif ou `fold` (jamais de cast).
- [ ] Les variantes s'appellent `Success` / `Err` (pas `Error`, qui masque `dart:core`).
- [ ] `haversineKm(Paris, Lyon)` ≈ 392 km (± 1 km).
- [ ] Aucun singleton statique : tout passe par des providers.

## 8. Tests attendus
- `result_test.dart` : `'fold calls onSuccess for Success'`, `'fold calls onFailure for Err'`, `'unwrap throws the failure for Err'`.
- `connectivity_service_test.dart` : `'isOnline is false when connectivity is none'`, `'isOnline is false when probe fails'`, `'onlineChanges emits distinct values'`.
- `geo_test.dart` : `'haversine distance between Paris and Lyon is about 392 km'`, `'distance to itself is zero'`.
- `debouncer_test.dart` (avec `fakeAsync`) : `'runs only the last action after the delay'`.

## 9. Questions de soutenance probables
- Pourquoi un `Result` plutôt que des exceptions dans le domain ?
- Pourquoi `connectivity_plus` ne suffit-il pas à savoir si on a Internet ?
- Pourquoi `sharedPreferencesProvider` lève-t-il une exception par défaut ?
