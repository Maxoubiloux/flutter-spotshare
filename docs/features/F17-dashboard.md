# F17 — Tableau de bord (mes spots, mes favoris)

> **Enablers** : F11, F13, F14 · **Débloque** : — · **Branche** : `feature/f17-dashboard`
> **Skills à lire** : `ui-guidelines` (§4, §6, §7), `riverpod-state`, `testing`

## 1. Objectif & exigences du sujet
Afficher sur la page profil deux onglets : l'historique des spots créés par l'utilisateur et l'accès rapide à ses favoris, avec transition Hero vers la fiche.
Exigences couvertes : §2.1 « Tableau de bord individuel : historique des spots créés et liste d'accès rapide aux spots mis en favoris » ; §3.4 Hero ; §3.5 layout adaptatif (grille responsive).

## 2. Contrats
**Consommés** : `ProfilePage` (F11, emplacement `// F17: dashboard tabs`), `spotsByAuthorProvider` (F05/F13), `favoritesProvider` (F14), `currentUserIdProvider`, `SpotImage`, `spotHeroTag` (F05), `AppAsyncView`, `AppEmptyState` (F02), `Routes.spot`.

**Fournis** (`lib/features/profile/presentation/widgets/dashboard/`) :
- `DashboardTabs` : `DefaultTabController` + `TabBar` (« Mes spots », « Mes favoris ») + `TabBarView`.
- `MySpotsGrid` (`ConsumerWidget`) : `GridView.builder`, nombre de colonnes `(width / 180).floor().clamp(2, 6)` via `LayoutBuilder` ; `AppAsyncView` sur `spotsByAuthorProvider(uid)`.
- `FavoritesGrid` (`ConsumerWidget`) : même grille sur `favoritesProvider`.
- `SpotGridTile({required String spotId, required String title, String? imageUrl, String? localPath, required String heroSource, bool isPendingSync})` : miniature `Hero(tag: spotHeroTag(heroSource, spotId))`, titre sur dégradé, badge « en attente » si `isPendingSync`, `onTap: context.push(Routes.spot(spotId), extra: heroSource)`.

Le `heroSource` est passé en `extra` à la route fiche (`'grid'` pour mes spots, `'fav'` pour les favoris) : F21 l'utilise pour reconstruire le même tag.

## 3. Fichiers à créer
```
lib/features/profile/presentation/widgets/dashboard/{dashboard_tabs,my_spots_grid,favorites_grid,spot_grid_tile}.dart
lib/features/profile/presentation/pages/profile_page.dart        (intégrer DashboardTabs)
test/features/profile/presentation/widgets/dashboard/my_spots_grid_test.dart
test/features/profile/presentation/widgets/dashboard/favorites_grid_test.dart
```

## 4. Backend
Lecture seule : `spots` filtrés par `authorId` (index `authorId ASC, createdAt DESC`, F13) et `users/{uid}/favorites` (F14).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `dashboardMySpots` | Mes spots | My spots |
| `dashboardFavorites` | Mes favoris | My favourites |
| `dashboardNoSpots` | Vous n'avez encore partagé aucun spot | You haven't shared any spot yet |
| `dashboardNoFavorites` | Aucun favori pour l'instant | No favourites yet |
| `dashboardCreateFirst` | Partager mon premier spot | Share my first spot |

## 6. Étapes (1 commit chacune)
1. `SpotGridTile` + `MySpotsGrid` + test → `feat(profile): add my spots grid`
2. `FavoritesGrid` + test → `feat(profile): add favourites grid`
3. `DashboardTabs` intégré à `ProfilePage` → `feat(profile): add dashboard tabs to profile page`

## 7. Critères d'acceptation
- [ ] 2 colonnes sur téléphone, 4 ou plus sur tablette, sans débordement en paysage.
- [ ] Taper une tuile anime la miniature vers la fiche (Hero) puis revient au retour.
- [ ] Un spot créé hors ligne apparaît immédiatement avec le badge « en attente » (après F34).
- [ ] États vide / chargement / erreur gérés.

## 8. Tests attendus
- `my_spots_grid_test.dart` : `'shows empty state with create button when user has no spots'`, `'shows one tile per spot'`, `'uses more columns on tablet width'`.
- `favorites_grid_test.dart` : `'shows favourites from provider'`, `'shows error view with retry'`.

## 9. Questions de soutenance probables
- Comment le nombre de colonnes est-il calculé ?
- Pourquoi le tag Hero contient-il une source (`grid`, `fav`) ?
- Pourquoi `GridView.builder` plutôt que `GridView(children: ...)` ?
