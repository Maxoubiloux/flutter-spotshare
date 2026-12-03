# F22 — Carte, clustering et proximité

> **Enablers** : F21, F30 · **Débloque** : — · **Branche** : `feature/f22-map`
> **Skills à lire** : `maps-geoloc` (§Clés, §Proximité, §Écran carte), `riverpod-state`, `ui-guidelines` (§6, §7), `testing` (§Carte)

## 1. Objectif & exigences du sujet
Vue carte secondaire : spots proches de l'utilisateur affichés en marqueurs regroupés (clustering), filtre par rayon et par catégorie, aperçu au tap puis ouverture de la fiche.
Exigences couvertes : §2.2 « Exploration cartographique secondaire… filtrer par proximité géolocalisée » ; grille §4 « carte, géolocalisation et clustering fluides » ; §3.4 zéro jank pendant les manipulations de carte ; grille §5 widget test de la carte.

## 2. Contrats
**Consommés** : `SpotRepository.getNearby`, `Spot`, `SpotCategory`, `SpotImage`, `spotHeroTag` (F05) ; `locationRepositoryProvider` / `currentPositionProvider` (F30) ; `GeoPosition`, `Debouncer` (F01) ; `RatingStars` (F16) ; `Routes.spot` ; `SpotDetailPage` (F21, cible du Hero `'map'`).

**Fournis** (`lib/features/map/`) :
```dart
// domain/entities/map_filter.dart
@freezed
abstract class MapFilter with _$MapFilter {
  const factory MapFilter({@Default(5) double radiusKm, SpotCategory? category, GeoPosition? center}) = _MapFilter;
  static const radiusOptions = <double>[1, 5, 10, 25];
}

// domain/usecases/get_nearby_spots.dart
class GetNearbySpots {
  const GetNearbySpots(this._repository);
  final SpotRepository _repository;
  /// Valide le rayon (0 < r <= 50 km) puis délègue ; le tri par distance est garanti par le repository.
  Future<Result<List<Spot>>> call({required GeoPosition center, required double radiusKm});
}
```
- `MapFilterController extends Notifier<MapFilter>` (`mapFilterControllerProvider`, autoDispose) : `setRadius`, `setCategory`, `moveCenter(GeoPosition)` (appelé dans `onCameraIdle` à travers un `Debouncer` de 400 ms). Le centre initial vient de `currentPositionProvider` ; repli sur Paris (48.8566, 2.3522) si permission refusée.
- `nearbySpotsProvider` : `FutureProvider.autoDispose<List<Spot>>` qui `watch` le filtre (centre + rayon) et appelle `GetNearbySpots`.
- `visibleSpotsProvider` : `Provider.autoDispose<AsyncValue<List<Spot>>>` dérivé, filtre par catégorie **sans** nouvelle requête.
- `markerIconsProvider` : `FutureProvider<Map<SpotCategory, BitmapDescriptor>>` (non autoDispose) — icônes générées **une seule fois** par catégorie (`BitmapDescriptor.bytes`).

Widgets (`presentation/`) :
- `MapPage` (route `/map`) : `Stack` > `SpotsMapView` + `MapFilterBar` (haut, `SafeArea`) + `MyLocationButton` + `RadiusSlider`/sélecteur.
- `SpotsMapView({required MapBuilder mapBuilder})` : reçoit le `GoogleMap` par un builder injectable (`mapBuilderProvider`) pour pouvoir le remplacer par un widget factice dans les tests. Construit les `Marker` avec `clusterManagerId` (**clustering natif `ClusterManager` de `google_maps_flutter` ≥ 2.9**), cercle du rayon (`Circle`), style sombre si thème sombre.
- `SpotPreviewSheet.show(context, spot)` : bottom sheet avec miniature `Hero(tag: spotHeroTag('map', spot.id))`, titre, `RatingStars`, distance (km, 1 décimale), bouton « Voir le spot » → `context.push(Routes.spot(spot.id), extra: 'map')`.
- `NearbyListToggle` : bascule carte ↔ liste (`ListView.builder` des spots triés par distance) — utile aussi pour l'accessibilité.
- `LocationDeniedBanner` : message + bouton « Ouvrir les réglages » si permission refusée.

## 3. Fichiers à créer
```
lib/features/map/domain/entities/map_filter.dart
lib/features/map/domain/usecases/get_nearby_spots.dart
lib/features/map/presentation/map_providers.dart
lib/features/map/presentation/controllers/map_filter_controller.dart
lib/features/map/presentation/pages/map_page.dart
lib/features/map/presentation/widgets/{spots_map_view,map_filter_bar,radius_selector,my_location_button,spot_preview_sheet,nearby_list,nearby_list_toggle,location_denied_banner,marker_icons}.dart
lib/features/map/presentation/map_styles.dart              (JSON du style sombre)
test/features/map/domain/usecases/get_nearby_spots_test.dart
test/features/map/presentation/controllers/map_filter_controller_test.dart
test/features/map/presentation/pages/map_page_test.dart
```
Remplacer le placeholder de `/map` dans `app_router.dart`.

## 4. Backend
- Clé **Maps SDK** uniquement (restreinte au package Android + SHA-1 et au bundle iOS) via `local.properties` / `Secrets.xcconfig` (mis en place en F00). Aucune autre clé côté client.
- Requête de proximité geohash : implémentée en F13 (`fetchWithin`).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `mapTitle` | Carte | Map |
| `mapRadius` | Rayon : {km} km | Radius: {km} km |
| `mapMyLocation` | Ma position | My location |
| `mapNoSpots` | Aucun spot dans ce rayon | No spots within this radius |
| `mapDistance` | à {km} km | {km} km away |
| `mapViewSpot` | Voir le spot | View spot |
| `mapShowList` | Liste | List |
| `mapShowMap` | Carte | Map |
| `mapLocationDenied` | Localisation refusée : la carte est centrée sur Paris | Location denied: map centred on Paris |
| `mapOpenSettings` | Ouvrir les réglages | Open settings |

## 6. Étapes (1 commit chacune)
1. `MapFilter`, `GetNearbySpots` + tests → `feat(map): add nearby spots use case and filter`
2. `MapFilterController`, providers dérivés, icônes en cache + tests → `feat(map): add map filter controller`
3. `MapPage` + `SpotsMapView` (GoogleMap, clustering, cercle de rayon) → `feat(map): display clustered spots on google map`
4. `SpotPreviewSheet` + Hero vers la fiche → `feat(map): add spot preview sheet`
5. Barre de filtres, rayon, ma position, liste, permission refusée → `feat(map): add radius and category filters`
6. Test widget avec carte factice → `test(map): cover map page with fake map builder`

## 7. Critères d'acceptation
- [ ] Les marqueurs se regroupent en clusters en dézoomant et se séparent en zoomant.
- [ ] Rechargement uniquement dans `onCameraIdle` (debounce), jamais dans `onCameraMove`.
- [ ] Changer de catégorie ne relance pas de requête réseau.
- [ ] Fonctionne hors ligne avec les spots en cache (repli haversine de F13).
- [ ] Style de carte sombre en thème sombre.

## 8. Tests attendus
- `get_nearby_spots_test.dart` : `'rejects radius above 50 km'`, `'delegates to repository'`.
- `map_filter_controller_test.dart` : `'setRadius updates filter'`, `'category filter does not change nearby query'`.
- `map_page_test.dart` (builder de carte factice) : `'shows one marker per visible spot'`, `'tapping a spot in list mode opens the preview'`, `'shows denied banner when location permission is refused'`.

## 9. Questions de soutenance probables
- Pourquoi la clé Maps SDK est-elle la seule clé côté client, et comment est-elle protégée ?
- Comment le clustering évite-t-il de surcharger la carte ?
- Pourquoi injecter le `GoogleMap` via un builder ?
