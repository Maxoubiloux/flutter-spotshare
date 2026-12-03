# F02 — Thème Material 3, localisation et widgets communs

> **Enablers** : F00 · **Débloque** : F03, F12, F31 · **Branche** : `feature/f02-theme-l10n`
> **Skills à lire** : `ui-guidelines` (§2, 3, 4, 6, 8, 9), `riverpod-state`

## 1. Objectif & exigences du sujet
Fournir l'identité visuelle M3 (clair + sombre), la localisation FR/EN et les widgets génériques d'état et de mise en page réutilisés par toutes les pages.
Exigences couvertes : Material 3, SafeArea, modes clair et sombre (§3.5), localisation FR/EN (§3.5), layout adaptatif téléphone/tablette (§3.5), `AnimatedSwitcher` pour les transitions d'état (§3.4).

## 2. Contrats fournis
| Élément | Fichier | Détail |
|---|---|---|
| `AppTheme.light()`, `AppTheme.dark()` | `lib/core/theme/app_theme.dart` | `ColorScheme.fromSeed(seedColor: Color(0xFF2E7D6B))`, `useMaterial3: true` |
| `AppSpacing` (`ThemeExtension`) | `lib/core/theme/app_spacing.dart` | `xs 4, sm 8, md 16, lg 24, xl 32` ; accès `context.spacing.md` |
| `context.l10n` | `lib/core/l10n/l10n_extension.dart` | `extension L10nX on BuildContext { AppLocalizations get l10n => AppLocalizations.of(this); }` |
| `failure.toMessage(context)` | `lib/core/l10n/failure_l10n.dart` | `extension FailureL10n on Failure` → message traduit par variante (switch exhaustif) |
| `AppLoader` | `lib/core/widgets/app_loader.dart` | `CircularProgressIndicator` centré, `const` |
| `AppErrorView({required Object error, VoidCallback? onRetry})` | `lib/core/widgets/app_error_view.dart` | affiche `failure.toMessage` si `error is Failure`, sinon message générique ; bouton « Réessayer » |
| `AppEmptyState({required String message, IconData icon})` | `lib/core/widgets/app_empty_state.dart` | |
| `AppAsyncView<T>({required AsyncValue<T> value, required Widget Function(T) data, VoidCallback? onRetry})` | `lib/core/widgets/app_async_view.dart` | `AnimatedSwitcher` (250 ms) + `switch` exhaustif loading/data/error, `ValueKey` par état |
| `WindowSize` + `context.windowSize` | `lib/core/widgets/window_size.dart` | `enum WindowSize { compact, medium, expanded }` (< 600, 600–840, > 840) basé sur `MediaQuery.sizeOf` |
| `ResponsiveScaffold` | `lib/core/widgets/responsive_scaffold.dart` | `NavigationBar` en compact, `NavigationRail` en medium/expanded ; paramètres `destinations`, `selectedIndex`, `onDestinationSelected`, `body` |
| `context.showError(String)` / `context.showInfo(String)` | `lib/core/widgets/snackbars.dart` | SnackBar M3 |

`app.dart` : `theme: AppTheme.light()`, `darkTheme: AppTheme.dark()`, `themeMode: ThemeMode.system`, `localizationsDelegates` / `supportedLocales` d'`AppLocalizations`. (F12 rendra `themeMode` et `locale` dynamiques.)

`test/helpers/pump_app.dart` : compléter `pumpApp` avec thème, l10n, paramètre `locale` (défaut `fr`) et `themeMode`.

## 3. Fichiers à créer
```
lib/core/theme/app_theme.dart
lib/core/theme/app_spacing.dart
lib/core/l10n/l10n_extension.dart
lib/core/l10n/failure_l10n.dart
lib/core/widgets/app_loader.dart
lib/core/widgets/app_error_view.dart
lib/core/widgets/app_empty_state.dart
lib/core/widgets/app_async_view.dart
lib/core/widgets/window_size.dart
lib/core/widgets/responsive_scaffold.dart
lib/core/widgets/snackbars.dart
test/core/l10n/failure_l10n_test.dart
test/core/widgets/app_async_view_test.dart
test/core/widgets/responsive_scaffold_test.dart
```
Note : `failure_l10n.dart` dépend de `Failure` (F01). Si F01 n'est pas encore mergé, faire cette partie en dernier commit, après le merge de F01.

## 4. Backend
Aucun.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `commonRetry` | Réessayer | Retry |
| `commonCancel` | Annuler | Cancel |
| `commonSave` | Enregistrer | Save |
| `commonDelete` | Supprimer | Delete |
| `commonEmpty` | Rien à afficher pour le moment | Nothing to show yet |
| `errorNetwork` | Pas de connexion réseau | No network connection |
| `errorPermission` | Action non autorisée | Action not allowed |
| `errorNotFound` | Élément introuvable | Item not found |
| `errorValidation` | Données invalides | Invalid data |
| `errorAuth` | Erreur d'authentification | Authentication error |
| `errorUnknown` | Une erreur est survenue | Something went wrong |
| `navFeed` | Découvrir | Discover |
| `navMap` | Carte | Map |
| `navProfile` | Profil | Profile |

## 6. Étapes (1 commit chacune)
1. `AppTheme` + `AppSpacing`, branchés dans `app.dart` → `feat(theme): add material 3 light and dark themes`
2. Extension `l10n`, clés communes FR/EN, `pumpApp` complété → `feat(l10n): add french and english common strings`
3. `AppLoader`, `AppErrorView`, `AppEmptyState`, `AppAsyncView`, snackbars + tests → `feat(core): add async state widgets`
4. `WindowSize` + `ResponsiveScaffold` + test → `feat(core): add responsive scaffold`
5. `failure_l10n.dart` + test → `feat(l10n): translate domain failures`

## 7. Critères d'acceptation
- [ ] Aucune couleur en dur dans `lib/` (hors graine du thème).
- [ ] `AppAsyncView` anime le passage loading → data → error avec `AnimatedSwitcher`.
- [ ] `ResponsiveScaffold` passe de `NavigationBar` à `NavigationRail` à 600 dp.
- [ ] Toutes les clés présentes dans les deux ARB.

## 8. Tests attendus
- `app_async_view_test.dart` : `'shows loader on AsyncLoading'`, `'shows data builder on AsyncData'`, `'shows error view with retry on AsyncError'`.
- `responsive_scaffold_test.dart` : `'uses NavigationBar under 600 dp'`, `'uses NavigationRail from 600 dp'` (via `tester.view.physicalSize`).
- `failure_l10n_test.dart` : `'NetworkFailure is translated in french and english'`.

## 9. Questions de soutenance probables
- Pourquoi `MediaQuery.sizeOf` plutôt que `MediaQuery.of(context).size` ?
- Comment fonctionne `ColorScheme.fromSeed` et pourquoi ne jamais coder une couleur en dur ?
- Pourquoi une `ValueKey` par état dans `AnimatedSwitcher` ?
