# F20 — Feed vertical immersif

> **Enablers** : F03, F05, F14, F15, F16 · **Débloque** : — (F23 et F34 y ajoutent des éléments) · **Branche** : `feature/f20-feed`
> **Skills à lire** : `ui-guidelines` (§5, §6, §7), `riverpod-state` (§Rebuilds chirurgicaux), `testing` (§Widget test)

## 1. Objectif & exigences du sujet
Écran principal : défilement vertical plein écran des spots (photo ou vidéo courte), avec like, note et commentaires directement sur la carte, filtre par catégorie et pagination fluide.
Exigences couvertes : §2.2 « Feed vertical immersif » et « Interactions directes sur le flux » ; §3.4 fluidité 60/120 fps, `CachedNetworkImage`, Hero ; §3.2 rebuilds chirurgicaux.

## 2. Contrats
**Consommés** : `spotRepositoryProvider`, `Spot`, `SpotCategory`, `SpotImage`, `CategoryChip`, `spotHeroTag` (F05) ; `LikeButton` (F14) ; `CommentButton` (F15) ; `RateButton`, `RatingStars` (F16) ; `AppAsyncView`, `AppEmptyState` (F02) ; `Routes.feed`, `Routes.spot`.

**Fournis** (`lib/features/feed/`) :
```dart
// presentation/controllers/feed_controller.dart
@freezed
abstract class FeedQuery with _$FeedQuery {
  const factory FeedQuery({@Default(10) int limit, SpotCategory? category}) = _FeedQuery;
}
class FeedController extends Notifier<FeedQuery> {
  static const pageSize = 10;
  @override FeedQuery build() => const FeedQuery();
  void loadMore() => state = state.copyWith(limit: state.limit + pageSize);
  void setCategory(SpotCategory? c) => state = FeedQuery(category: c);
}
final feedControllerProvider = NotifierProvider<FeedController, FeedQuery>(FeedController.new);
final feedProvider = StreamProvider.autoDispose<List<Spot>>((ref) {
  final q = ref.watch(feedControllerProvider);
  return ref.watch(spotRepositoryProvider).watchFeed(limit: q.limit, category: q.category);
});
```
Lecture directe d'un stream du repository (pas de use case « passe-plat », documenté par un commentaire, conformément au skill `architecture`).

Widgets (`presentation/`) :
- `FeedPage` (`ConsumerWidget`, route `/feed`) : `Scaffold(extendBodyBehindAppBar: true)`, `AppAsyncView` sur `feedProvider` → `FeedPager`. **Pas de `SafeArea`** globale : les insets sont gérés par `MediaQuery.paddingOf` dans les overlays.
- `FeedPager` (`StatefulWidget` — possède le `PageController`, autorisé) : `PageView.builder(scrollDirection: Axis.vertical)` ; dans `onPageChanged(i)` : `ref.read(feedControllerProvider.notifier).loadMore()` si `i >= spots.length - 3`, et `precacheImage` de l'image `i + 1`. Garde l'index courant pour la vidéo.
- `FeedCard({required Spot spot, required bool isActive})` : `RepaintBoundary` > `Stack` : `FeedMedia`, dégradé, `FeedInfoOverlay`, `FeedActionsBar`.
- `FeedMedia` : si `spot.videoUrl != null` → `FeedVideo` sinon `Hero(tag: spotHeroTag('feed', spot.id), child: SpotImage(...))` en `BoxFit.cover`.
- `FeedVideo({required String url, required bool isActive})` (`StatefulWidget` : possède le `VideoPlayerController`, `dispose()` obligatoire) : lecture en boucle, muet, seulement si `isActive` ; pause sinon.
- `FeedInfoOverlay` : titre, `CategoryChip`, adresse, `RatingStars` ; taper ouvre `context.push(Routes.spot(spot.id), extra: 'feed')`.
- `FeedActionsBar({required String spotId})` : colonne `LikeButton(style: overlay)`, `RateButton(style: overlay)`, `CommentButton(style: overlay)` — **chaque bouton est son propre `ConsumerWidget`**. Laisser un commentaire `// F23: ShareButton`.
- `FeedCategoryFilter` : rangée de `FilterChip` en haut (dans `SafeArea(bottom: false)`), sélectionne via `setCategory`.
- `FeedEmptyView` : `AppEmptyState` + bouton « Ajouter un spot » (`Routes.spotNew`).

Responsive : sur `WindowSize.expanded`, `FeedCard` est centrée avec une largeur max de 600 dp (ratio 9:16) et les actions restent à droite de la carte.

## 3. Fichiers à créer
```
lib/features/feed/presentation/controllers/feed_controller.dart
lib/features/feed/presentation/feed_providers.dart
lib/features/feed/presentation/pages/feed_page.dart
lib/features/feed/presentation/widgets/{feed_pager,feed_card,feed_media,feed_video,feed_info_overlay,feed_actions_bar,feed_category_filter,feed_empty_view}.dart
test/features/feed/presentation/controllers/feed_controller_test.dart
test/features/feed/presentation/pages/feed_page_test.dart
test/features/feed/presentation/widgets/feed_card_test.dart
```
Remplacer le placeholder de `/feed` dans `app_router.dart`.

## 4. Backend
Lecture seule via `SpotRepository` (fake ou réel).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `feedTitle` | Découvrir | Discover |
| `feedEmpty` | Aucun spot pour l'instant | No spots yet |
| `feedAddSpot` | Ajouter un spot | Add a spot |
| `feedAllCategories` | Tout | All |
| `feedOpenDetail` | Voir le spot | View spot |
| `feedVideoLabel` | Vidéo du spot | Spot video |

## 6. Étapes (1 commit chacune)
1. `FeedQuery`, `FeedController`, `feedProvider` + tests → `feat(feed): add paginated feed controller`
2. `FeedPage`, `FeedPager`, `FeedCard`, `FeedMedia` (photo) → `feat(feed): add vertical full-screen feed`
3. `FeedInfoOverlay` + `FeedActionsBar` (like, note, commentaires) → `feat(feed): add inline actions on feed cards`
4. `FeedVideo` (lecture de la page courante seulement) → `feat(feed): play short videos in feed`
5. `FeedCategoryFilter`, état vide, layout tablette → `feat(feed): add category filter and tablet layout`
6. Tests widgets → `test(feed): cover feed page and card`

## 7. Critères d'acceptation
- [ ] Défilement fluide sur appareil physique en mode profile (barres UI/Raster < 16 ms).
- [ ] Liker sur la carte ne reconstruit pas la `FeedCard` (vérifié avec DevTools).
- [ ] Une seule vidéo initialisée et jouée à la fois ; contrôleurs libérés hors écran.
- [ ] Pagination : les spots suivants arrivent avant d'atteindre la fin.
- [ ] Hero fonctionnel vers la fiche.

## 8. Tests attendus
- `feed_controller_test.dart` : `'loadMore increases limit by page size'`, `'setCategory resets limit'`.
- `feed_page_test.dart` (repository overridé par `FakeSpotRepository`) : `'shows loader then first spot title'`, `'shows empty state when no spots'`, `'shows error view with retry on stream error'`.
- `feed_card_test.dart` : `'displays like, rate and comment buttons'`, `'tapping info opens spot detail route'`.

## 9. Questions de soutenance probables
- Comment la pagination est-elle déclenchée ?
- Pourquoi chaque bouton d'action est-il un `ConsumerWidget` séparé ?
- Pourquoi le `PageController` justifie-t-il un `StatefulWidget` ?
