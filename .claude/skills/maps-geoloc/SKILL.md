---
name: maps-geoloc
description: Carte et géolocalisation de SpotShare — google_maps_flutter, clustering de marqueurs, position GPS (geolocator), requêtes de proximité par geohash, recherche d'adresse et géocodage inverse via Cloud Functions, gestion des clés Maps. À utiliser pour l'écran carte, le filtre par distance ou la localisation d'un spot lors de la création.
---

# Carte & géolocalisation

## Clés et configuration
- **Maps SDK** (affichage de la carte) : c'est la seule clé présente côté client, et elle est inévitable. Elle est **restreinte** dans Google Cloud Console : Android (package + SHA-1 debug/release), iOS (bundle ID), et seulement les API « Maps SDK for Android/iOS ».
  - Android : `android/app/src/main/AndroidManifest.xml` → `<meta-data android:name="com.google.android.geo.API_KEY" android:value="${MAPS_API_KEY}"/>`, avec `manifestPlaceholders` lus depuis `local.properties` (gitignoré) dans `build.gradle.kts`.
  - iOS : `GMSServices.provideAPIKey(...)` dans `AppDelegate.swift`, avec une valeur lue depuis `Info.plist` ← variable de build `MAPS_API_KEY` définie dans un `.xcconfig` gitignoré.
- **Geocoding / Places** : jamais dans le client. Ces appels passent par les Functions `geocode`, `reverseGeocode` et `placesAutocomplete` (voir `firebase-backend`).
- Documenter la procédure dans le README (section « Variables d'environnement »), avec des fichiers `*.example`.

## Position GPS (`geolocator`)
```dart
Future<Result<GeoPosition>> currentPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) return const Err(LocationDisabledFailure());
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
  if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
    return const Err(PermissionFailure('location'));
  }
  final p = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)),
  );
  return Success(GeoPosition(p.latitude, p.longitude));
}
```
- Encapsulé dans un `LocationService` (data) derrière une interface, donc mockable en test.
- Prévoir un fallback `getLastKnownPosition()` et un repli sur la recherche textuelle si la permission est refusée.
- Permissions : `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` (Android), `NSLocationWhenInUseUsageDescription` (iOS).

## Proximité (geohash)
- Chaque spot stocke `geo: {geohash, geopoint}` (format `geoflutterfire_plus`).
- Requête : `GeoCollectionReference(spotsRef).subscribeWithin(center: GeoFirePoint(GeoPoint(lat, lng)), radiusInKm: r, field: 'geo', geopointFrom: ...)`.
- Filtre de rayon (1, 5, 10, 25 km) : `MapFilterController extends Notifier<MapFilter>` ; la liste filtrée est un `Provider` dérivé.
- Hors ligne : filtrer les spots en cache Drift avec la distance haversine (`Geolocator.distanceBetween`). Le calcul pur est dans `core/utils` et testé unitairement.

## Écran carte
- `GoogleMap(initialCameraPosition:, markers:, onCameraIdle:, myLocationEnabled: true, myLocationButtonEnabled: false)`.
- **Clustering** : `google_maps_cluster_manager_2` (marqueurs regroupés selon le zoom), ou `ClusterManager` natif de `google_maps_flutter` ≥ 2.9 (`clusterManagers:` + `Marker.clusterManagerId`). Choisir un seul et le documenter.
- Icônes de marqueur : `BitmapDescriptor.bytes(...)` généré **une fois** par catégorie et mis en cache (pas à chaque build).
- Recharger les spots dans `onCameraIdle` (pas dans `onCameraMove`) avec debounce, pour éviter le jank.
- Tap sur un marqueur → bottom sheet aperçu (`Hero` sur la miniature) → fiche.
- Style sombre : `GoogleMap(style: isDark ? darkMapStyleJson : null)`.
- Le widget carte est **encapsulé** (`SpotsMapView`) et le `GoogleMap` est injecté via un builder, ce qui permet de le remplacer par un `Placeholder` dans les widget tests : les platform views ne s'exécutent pas sous `flutter test`.

## Localisation à la création
1. Bouton « Ma position » → GPS → `reverseGeocode` (Function) → adresse pré-remplie.
2. Champ « Rechercher une adresse » : saisie, debounce 300 ms (`Timer` dans le Notifier, annulé dans `ref.onDispose`) → `placesAutocomplete` → liste de suggestions → `geocode` → lat/lng.
3. Mini-carte de confirmation avec marqueur déplaçable (`draggable: true`, `onDragEnd`).
4. Hors ligne : enregistrer lat/lng GPS seuls, puis compléter l'adresse lors de la synchronisation (op `resolveAddress`).

## Tests
- Haversine et geohash : tests unitaires purs.
- `MapFilterController` : rayon et catégorie → liste dérivée.
- `LocationService` mocké : permission refusée → `PermissionFailure` → UI de repli affichée (widget test).
