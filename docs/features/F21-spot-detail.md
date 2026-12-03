# F21 — Fiche spot

> **Enablers** : F03, F05, F14, F15, F16 · **Débloque** : F22, F23 · **Branche** : `feature/f21-spot-detail`
> **Skills à lire** : `ui-guidelines` (§4, §6, §7), `media-annotation` (§Galerie), `riverpod-state`, `testing`

## 1. Objectif & exigences du sujet
Écran de détail d'un spot : informations complètes, carrousel d'images avec plein écran zoomable, note moyenne, avis de la communauté et actions sociales.
Exigences couvertes : §2.3 « Informations détaillées » (titre, description, catégorie, adresse, note moyenne, tags), « Galerie média » (swipe + plein écran), « Avis & interactions » ; §3.4 Hero et `AnimatedSwitcher` ; grille §5 widget test de la fiche lieu.

## 2. Contrats
**Consommés** : `spotProvider`, `Spot`, `SpotImage`, `CategoryChip`, `spotHeroTag` (F05) ; `LikeButton` (F14) ; `CommentButton` (F15) ; `RatingSummary`, `RateButton`, `ReviewsList` (F16) ; `currentUserIdProvider` (F10) ; `Routes.spot`, `Routes.spotEdit`, `Routes.spotGallery` ; `WindowSize`.

**Fournis** (`lib/features/spot_detail/presentation/`) :
- `SpotDetailPage({required String spotId, String heroSource = 'feed'})` (route `/spot/:id`, `heroSource` lu dans `state.extra`) : `AnimatedSwitcher` + `switch` exhaustif sur `spotProvider(spotId)` : données → `SpotDetailView`, `null` → `AppEmptyState` (spot introuvable), erreur → `AppErrorView` avec retry, chargement → `AppLoader`. Code de référence : `templates/feature/presentation.dart.tmpl`.
- `SpotDetailView({required Spot spot, required String heroSource})` : `CustomScrollView` avec `SliverAppBar` (galerie en `flexibleSpace`, bouton modifier si `spot.authorId == currentUid`), puis `SpotHeader`, `SpotActionsBar`, `SpotInfoSection`, `SpotDescription`, `ReviewsList`.
  - Layout `expanded` (tablette paysage) : deux colonnes — galerie à gauche, informations et avis à droite.
- `SpotGallery({required Spot spot, required String heroSource})` (`StatefulWidget` : possède le `PageController`) : `PageView.builder` horizontal + `GalleryDots` ; la **première** image est enveloppée dans `Hero(tag: spotHeroTag(heroSource, spot.id))` ; tap → `context.push(Routes.spotGallery(spot.id, index))`. Affiche `localPhotoPaths` si `photoUrls` est vide (spot hors ligne).
- `GalleryDots({required int count, required int index})` : `const`, `AnimatedContainer` par point.
- `FullscreenGalleryPage({required String spotId, required int initialIndex})` (route `/spot/:id/gallery?i=`) : fond noir, `PageView` + `InteractiveViewer(minScale: 1, maxScale: 4)`, image haute résolution (`memCacheWidth` = largeur écran × dpr), fermeture par bouton et par glissement vers le bas (`Dismissible` vertical), Hero sur l'image d'index 0.
- `SpotHeader` : titre (`headlineSmall`), `CategoryChip`, `RatingSummary(spotId)`, badge `spotPendingSync` si `isPendingSync`.
- `SpotActionsBar({required String spotId})` : `LikeButton`, `RateButton`, `CommentButton` en style `standard`. Laisser `// F23: ShareButton`.
- `SpotInfoSection` : adresse (icône lieu), tags (`Wrap` de `Chip`), auteur, date de création localisée.
- `SpotDescription` : texte avec « Voir plus / Voir moins » (`AnimatedSize` ; `setState` toléré, état visuel local d'un widget feuille).

## 3. Fichiers à créer
```
lib/features/spot_detail/presentation/pages/{spot_detail_page,fullscreen_gallery_page}.dart
lib/features/spot_detail/presentation/widgets/{spot_detail_view,spot_gallery,gallery_dots,spot_header,spot_actions_bar,spot_info_section,spot_description}.dart
test/features/spot_detail/presentation/pages/spot_detail_page_test.dart
test/features/spot_detail/presentation/pages/fullscreen_gallery_page_test.dart
test/features/spot_detail/presentation/widgets/spot_gallery_test.dart
```
Remplacer les placeholders de `/spot/:id` et `/spot/:id/gallery` dans `app_router.dart`.

## 4. Backend
Lecture seule (spot, avis, état du like).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `detailNotFound` | Ce spot n'existe plus | This spot no longer exists |
| `detailEdit` | Modifier | Edit |
| `detailAddress` | Adresse | Address |
| `detailTags` | Tags | Tags |
| `detailBy` | Partagé par {name} | Shared by {name} |
| `detailCreatedOn` | Ajouté le {date} | Added on {date} |
| `detailSeeMore` | Voir plus | See more |
| `detailSeeLess` | Voir moins | See less |
| `detailPhotoLabel` | Photo {index} sur {count} | Photo {index} of {count} |
| `detailCloseGallery` | Fermer la galerie | Close gallery |

## 6. Étapes (1 commit chacune)
1. `SpotDetailPage` avec états + `SpotDetailView` (header, infos, description) → `feat(spot_detail): add spot detail page`
2. `SpotGallery` + `GalleryDots` + Hero → `feat(spot_detail): add swipeable photo carousel`
3. `FullscreenGalleryPage` zoomable → `feat(spot_detail): add zoomable fullscreen gallery`
4. `SpotActionsBar` + `ReviewsList` + bouton modifier → `feat(spot_detail): add social actions and reviews`
5. Layout deux colonnes tablette → `feat(spot_detail): add tablet two-pane layout`
6. Tests widgets → `test(spot_detail): cover detail page states and gallery`

## 7. Critères d'acceptation
- [ ] Toutes les informations exigées par §2.3 sont visibles.
- [ ] Hero fluide depuis le feed, la grille du dashboard et (plus tard) la carte.
- [ ] Zoom ×4 et retour fluides en plein écran.
- [ ] Les 4 états (chargement, données, introuvable, erreur) sont gérés avec `AnimatedSwitcher`.
- [ ] Fiche fonctionnelle hors ligne pour un spot en cache.

## 8. Tests attendus
- `spot_detail_page_test.dart` : `'shows loader then title, category, address, tags and average rating'`, `'shows not found state when spot is null'`, `'shows error view and retries'`, `'shows edit button only for the author'`.
- `spot_gallery_test.dart` : `'swiping updates the active dot'`, `'tapping an image opens fullscreen route'`.
- `fullscreen_gallery_page_test.dart` : `'starts at the requested index'`.

## 9. Questions de soutenance probables
- Comment fonctionne l'animation Hero entre le feed et la fiche ?
- Pourquoi `InteractiveViewer` et quelle taille d'image décoder en plein écran ?
- Pourquoi un `switch` exhaustif sur l'`AsyncValue` ?
