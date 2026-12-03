# F30 — Localisation GPS et géocodage via Cloud Function

> **Enablers** : F01 · **Débloque** : F22, F33 · **Branche** : `feature/f30-location-geocoding`
> **Skills à lire** : `maps-geoloc` (§Position GPS, §Localisation à la création), `firebase-backend` (§Cloud Functions, + `functions.md`), `testing`

## 1. Objectif & exigences du sujet
Fournir la position GPS de l'utilisateur et la recherche d'adresse / le géocodage inverse **sans jamais exposer de clé d'API dans l'app** : les appels Google Geocoding / Places passent par des Cloud Functions qui détiennent la clé en secret.
Exigences couvertes : §2.4 « Attribution automatique du lieu par géolocalisation GPS ou recherche textuelle d'adresse » ; §4.3 « Masquage des clés d'API… dans des Cloud Functions » ; grille §3 « Cloud Functions pour… le masquage des clés d'API ».

## 2. Contrats
**Consommés** : `GeoPosition`, `Result`, `Failure` (F01), `firebaseFunctionsProvider` (F01).

**Fournis** (`lib/features/location/`) :
```dart
// domain/entities/address_suggestion.dart
@freezed
abstract class AddressSuggestion with _$AddressSuggestion {
  const factory AddressSuggestion({required String label, required double lat, required double lng}) = _AddressSuggestion;
}

// domain/repositories/location_repository.dart
abstract interface class LocationRepository {
  /// Erreurs : PermissionFailure('location-denied'), PermissionFailure('location-disabled'), NetworkFailure (timeout).
  Future<Result<GeoPosition>> currentPosition();
  Future<bool> openAppSettings();
}

// domain/repositories/geocoding_repository.dart
abstract interface class GeocodingRepository {
  Future<Result<List<AddressSuggestion>>> search(String query, {required String lang}); // Function geocode
  Future<Result<String>> reverseGeocode(GeoPosition position, {required String lang});  // Function reverseGeocode
}
```
- Use cases : `GetCurrentPosition`, `SearchAddress` (requête `trim()`, 3 à 200 caractères, sinon `Success([])` sans appel réseau), `ReverseGeocode`.
- Data :
  - `GeolocatorDataSource` : code du skill `maps-geoloc` (§Position GPS), `timeLimit` 10 s, repli `getLastKnownPosition()`.
  - `GeocodingFunctionsDataSource` : `functions.httpsCallable('geocode')` / `('reverseGeocode')` ; `FirebaseFunctionsException` → `Failure` (`unauthenticated` → `AuthFailure`, `invalid-argument` → `ValidationFailure`, `unavailable`/`deadline-exceeded` → `NetworkFailure`).
- Providers (`presentation/location_providers.dart`) : `locationRepositoryProvider`, `geocodingRepositoryProvider`, `getCurrentPositionProvider`, `searchAddressProvider`, `reverseGeocodeProvider`, `currentPositionProvider` (`FutureProvider.autoDispose<GeoPosition>` qui `unwrap` le résultat).

Pas d'écran dans ce ticket : l'UI de recherche d'adresse est dans F33, la carte dans F22.

## 3. Fichiers à créer
```
lib/features/location/domain/entities/address_suggestion.dart
lib/features/location/domain/repositories/{location_repository,geocoding_repository}.dart
lib/features/location/domain/usecases/{get_current_position,search_address,reverse_geocode}.dart
lib/features/location/data/datasources/{geolocator_data_source,geocoding_functions_data_source}.dart
lib/features/location/data/repositories/{location_repository_impl,geocoding_repository_impl}.dart
lib/features/location/presentation/location_providers.dart
functions/src/geo.ts
functions/src/index.ts                         (export geocode, reverseGeocode)
functions/test/geo.test.ts
test/features/location/domain/usecases/search_address_test.dart
test/features/location/data/repositories/{location_repository_impl_test,geocoding_repository_impl_test}.dart
```

## 4. Backend
- Functions `geocode` et `reverseGeocode` (`onCall`, `secrets: [MAPS_API_KEY]`, `enforceAppCheck: true`, refus si `!req.auth`), code de `functions.md`. `reverseGeocode` reçoit `{ lat, lng, lang }` (bornes vérifiées) et renvoie `formatted_address` du premier résultat.
- Secret : `firebase functions:secrets:set MAPS_API_KEY` (fait par l'équipe, jamais committé) ; pour l'émulateur `functions/.secret.local` (gitignoré).
- `enforceAppCheck` : en dev, le provider debug d'App Check est activé dans `main.dart` (`FirebaseAppCheck.instance.activate(providerAndroid: AndroidDebugProvider(), providerApple: AppleDebugProvider())` si `kDebugMode`, Play Integrity / DeviceCheck sinon).
- Permissions : `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` (Android), `NSLocationWhenInUseUsageDescription` FR/EN (iOS).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `locationDenied` | Autorisez la localisation pour utiliser votre position | Allow location access to use your position |
| `locationDisabled` | Activez la localisation de l'appareil | Turn on device location |
| `locationOpenSettings` | Ouvrir les réglages | Open settings |
| `locationUnavailable` | Position indisponible | Position unavailable |

Compléter `failure_l10n.dart` (F02) pour `location-denied` et `location-disabled`.

## 6. Étapes (1 commit chacune)
1. Function `geocode` / `reverseGeocode` + tests (`fetch` mocké) → `feat(functions): add geocoding proxy with secret api key`
2. Domain (entité, interfaces, use cases) + tests → `feat(location): add location and geocoding domain`
3. `GeolocatorDataSource` + `LocationRepositoryImpl` + tests + permissions plateformes → `feat(location): add gps position repository`
4. `GeocodingFunctionsDataSource` + `GeocodingRepositoryImpl` + tests → `feat(location): call geocoding functions`
5. Providers + App Check → `feat(location): wire location providers and app check`

## 7. Critères d'acceptation
- [ ] `grep -ri "AIza" lib/` ne retourne rien (aucune clé dans le client).
- [ ] Un appel non authentifié à `geocode` est refusé (`unauthenticated`).
- [ ] Permission refusée → `PermissionFailure`, jamais d'exception non gérée.
- [ ] `npm --prefix functions run build`, `lint` et `test` passent.

## 8. Tests attendus
- `search_address_test.dart` : `'returns empty list for queries shorter than 3 characters without calling repository'`.
- `location_repository_impl_test.dart` (datasource mockée) : `'maps denied permission to PermissionFailure'`, `'returns position when granted'`.
- `geocoding_repository_impl_test.dart` : `'maps functions unauthenticated to AuthFailure'`, `'parses suggestions'`.
- `functions/test/geo.test.ts` : `'rejects unauthenticated calls'`, `'rejects too short address'`, `'returns at most 5 results'`.

## 9. Questions de soutenance probables
- Montrez où se trouve la clé Geocoding : pourquoi n'est-elle pas dans l'APK ?
- À quoi sert App Check sur ces Functions ?
- Que se passe-t-il si l'utilisateur refuse la localisation ?
