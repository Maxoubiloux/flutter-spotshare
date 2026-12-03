# F03 — Routeur go_router et shell de navigation

> **Enablers** : F01, F02 · **Débloque** : F10, F20, F21 · **Branche** : `feature/f03-router-shell`
> **Skills à lire** : `architecture`, `riverpod-state`, `ui-guidelines` (§4)

## 1. Objectif & exigences du sujet
Déclarer **toutes** les routes de l'application dès maintenant (avec des pages provisoires), le shell à onglets responsive et la redirection selon l'état d'authentification, pour que chaque ticket suivant n'ait qu'à remplacer sa page.
Exigences couvertes : navigation typée, routes protégées par l'auth (§4.1), layout adaptatif (§3.5), base des deep links (§2.5).

## 2. Contrats fournis

### Routes (`lib/core/router/routes.dart`)
```dart
abstract final class Routes {
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const feed = '/feed';
  static const map = '/map';
  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const settings = '/settings';
  static const spotNew = '/spot/new';
  static const spotPattern = '/spot/:id';
  static String spot(String id) => '/spot/$id';
  static String spotEdit(String id) => '/spot/$id/edit';
  static String spotGallery(String id, int index) => '/spot/$id/gallery?i=$index';

  /// Routes accessibles sans être connecté.
  static const public = {login, register, forgotPassword};
}
```

| Route | Page finale (ticket) | Emplacement |
|---|---|---|
| `/login`, `/register`, `/forgot-password` | F10 | hors shell |
| `/feed` | F20 | onglet 0 du shell |
| `/map` | F22 | onglet 1 du shell |
| `/profile` | F11 / F17 | onglet 2 du shell |
| `/profile/edit` | F11 | hors shell |
| `/settings` | F12 | hors shell |
| `/spot/new` | F33 | hors shell (**déclarée avant** `/spot/:id`) |
| `/spot/:id` | F21 | hors shell |
| `/spot/:id/edit` | F33 | sous-route de `/spot/:id` |
| `/spot/:id/gallery?i=` | F21 | sous-route de `/spot/:id`, modale plein écran |

### Session provisoire (remplacée en F10)
- `AppUser` (freezed) dans `lib/features/auth/domain/entities/app_user.dart` : `uid`, `email`, `displayName?`, `photoUrl?`.
- Dans `lib/features/auth/presentation/auth_providers.dart` :
  - `authStateProvider` : `StreamProvider<AppUser?>` — **stub** qui émet `const AppUser(uid: 'dev-user', email: 'dev@spotshare.app')` (F10 remplace le corps).
  - `currentUserIdProvider` : `Provider<String?>` = `ref.watch(authStateProvider).value?.uid`.

### Routeur
- `computeRedirect({required AsyncValue<AppUser?> auth, required Uri location})` → `String?` dans `lib/core/router/auth_redirect.dart` (fonction pure, testable) :
  - auth en chargement → `null` (pas de redirection) ;
  - non connecté et route non publique → `'/login?from=<location encodée>'` ;
  - connecté et route publique → valeur de `from` si présente, sinon `Routes.feed`.
- `RouterRefresh` (`lib/core/router/router_refresh.dart`) : `ChangeNotifier` qui appelle `notifyListeners()` quand `authStateProvider` change (via `ref.listen`).
- `appRouterProvider` (`lib/core/router/app_router.dart`) : `Provider<GoRouter>` **non autoDispose**, `initialLocation: Routes.feed`, `refreshListenable`, `redirect` qui appelle `computeRedirect`.
- `StatefulShellRoute.indexedStack` pour feed / map / profile, rendu par `AppShell` (`lib/core/router/app_shell.dart`) qui utilise `ResponsiveScaffold` (F02) + un `FloatingActionButton` « + » qui ouvre `Routes.spotNew`.
- `PlaceholderPage(title)` (`lib/core/router/placeholder_page.dart`) pour toutes les pages pas encore livrées.
- `app.dart` passe à `MaterialApp.router(routerConfig: ref.watch(appRouterProvider), ...)`.

## 3. Fichiers à créer
```
lib/core/router/routes.dart
lib/core/router/auth_redirect.dart
lib/core/router/router_refresh.dart
lib/core/router/app_router.dart
lib/core/router/app_shell.dart
lib/core/router/placeholder_page.dart
lib/features/auth/domain/entities/app_user.dart
lib/features/auth/presentation/auth_providers.dart
test/core/router/auth_redirect_test.dart
test/core/router/app_shell_test.dart
```

## 4. Backend
Aucun.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `shellCreateSpot` | Ajouter un spot | Add a spot |
| `placeholderComingSoon` | Bientôt disponible | Coming soon |

## 6. Étapes (1 commit chacune)
1. `Routes` + `PlaceholderPage` → `feat(router): declare app routes`
2. `AppUser` + `authStateProvider` stub + `currentUserIdProvider` → `feat(auth): add app user entity and session stub`
3. `computeRedirect` + tests → `feat(router): add auth redirect logic`
4. `appRouterProvider`, `RouterRefresh`, `AppShell`, `MaterialApp.router` → `feat(router): add responsive shell navigation`
5. Test du shell → `test(router): cover shell navigation`

## 7. Critères d'acceptation
- [ ] Aucun chemin écrit en dur hors de `Routes` (`context.go(Routes.spot(id))`).
- [ ] Changer d'onglet conserve l'état de chaque onglet (`indexedStack`).
- [ ] Le FAB ouvre `/spot/new` sans être capturé par `/spot/:id`.
- [ ] `/login?from=/spot/abc` renvoie vers `/spot/abc` après connexion (utile aux deep links F23).

## 8. Tests attendus
- `auth_redirect_test.dart` : `'redirects to login with from when signed out on a private route'`, `'does not redirect while auth is loading'`, `'redirects signed-in user away from login to from parameter'`, `'redirects signed-in user from login to feed by default'`.
- `app_shell_test.dart` : `'tapping map destination shows the map branch'`.

## 9. Questions de soutenance probables
- Pourquoi `StatefulShellRoute.indexedStack` plutôt qu'un `ShellRoute` simple ?
- Comment le routeur réagit-il à une déconnexion ? (`refreshListenable`)
- Pourquoi la logique de redirection est-elle une fonction pure séparée ?
