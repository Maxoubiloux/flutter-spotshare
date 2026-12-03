# F12 — Réglages thème et langue persistés

> **Enablers** : F02, F11 · **Débloque** : — · **Branche** : `feature/f12-settings`
> **Skills à lire** : `ui-guidelines` (§3, §8), `riverpod-state` (§Quel provider choisir)

## 1. Objectif & exigences du sujet
Laisser l'utilisateur choisir le thème (système / clair / sombre) et la langue (système / français / anglais), appliquer le choix immédiatement et le conserver entre deux lancements.
Exigences couvertes : §3.5 « La langue choisie par l'utilisateur doit être persistée », thème clair et sombre ; §2.1 préférences du profil.

## 2. Contrats
**Consommés** : `sharedPreferencesProvider` (F01), `profileRepositoryProvider`, `currentUserIdProvider`, `AppThemePreference` (F11), `Routes.settings`.

**Fournis** (`lib/features/settings/`) :
```dart
// domain/repositories/settings_repository.dart
abstract interface class SettingsRepository {
  AppThemePreference readTheme();
  Future<void> saveTheme(AppThemePreference value);
  String? readLocale();                 // 'fr' | 'en' | null
  Future<void> saveLocale(String? value);
}
```
- `SettingsRepositoryImpl` sur `SharedPreferences` (clés `settings.theme`, `settings.locale`) — lecture **synchrone** pour éviter un flash au démarrage.
- Use cases : `ChangeTheme`, `ChangeLocale` : sauvegardent en local **puis** synchronisent dans `users/{uid}` via `ProfileRepository.updateProfile` (échec réseau ignoré, la valeur locale fait foi).
- `ThemeController extends Notifier<ThemeMode>` (`themeControllerProvider`, non autoDispose) : `build()` lit `readTheme()` ; `set(AppThemePreference)`.
- `LocaleController extends Notifier<Locale?>` (`localeControllerProvider`, non autoDispose) : `null` = langue du système ; `set(String?)`.
- `app.dart` : `themeMode: ref.watch(themeControllerProvider)`, `locale: ref.watch(localeControllerProvider)`.
- `SettingsPage` (`/settings`) : `ThemeSelector` (`SegmentedButton<AppThemePreference>`), `LanguageSelector` (`RadioListTile` ou `SegmentedButton`), section « À propos » (version). Chaque sélecteur est un `ConsumerWidget` indépendant.

## 3. Fichiers à créer
```
lib/features/settings/domain/repositories/settings_repository.dart
lib/features/settings/domain/usecases/{change_theme,change_locale}.dart
lib/features/settings/data/repositories/settings_repository_impl.dart
lib/features/settings/presentation/settings_providers.dart
lib/features/settings/presentation/controllers/{theme_controller,locale_controller}.dart
lib/features/settings/presentation/pages/settings_page.dart
lib/features/settings/presentation/widgets/{theme_selector,language_selector}.dart
test/features/settings/data/repositories/settings_repository_impl_test.dart
test/features/settings/presentation/controllers/{theme_controller_test,locale_controller_test}.dart
test/features/settings/presentation/pages/settings_page_test.dart
```

## 4. Backend
Écrit `users/{uid}.locale` et `users/{uid}.themeMode` (déjà autorisés par les règles F11).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `settingsTitle` | Réglages | Settings |
| `settingsTheme` | Thème | Theme |
| `settingsThemeSystem` | Système | System |
| `settingsThemeLight` | Clair | Light |
| `settingsThemeDark` | Sombre | Dark |
| `settingsLanguage` | Langue | Language |
| `settingsLanguageSystem` | Langue du téléphone | Device language |
| `settingsLanguageFr` | Français | French |
| `settingsLanguageEn` | Anglais | English |
| `settingsAbout` | À propos | About |

## 6. Étapes (1 commit chacune)
1. `SettingsRepository` + impl + tests (`SharedPreferences.setMockInitialValues`) → `feat(settings): persist theme and locale preferences`
2. Use cases + controllers + tests, branchement dans `app.dart` → `feat(settings): apply theme and locale at runtime`
3. `SettingsPage` + sélecteurs + test widget → `feat(settings): add settings page`

## 7. Critères d'acceptation
- [ ] Changer la langue traduit toute l'app immédiatement, sans redémarrage.
- [ ] Après fermeture/réouverture, thème et langue sont conservés, même hors ligne.
- [ ] Le choix est recopié dans le profil Firestore quand le réseau est disponible.
- [ ] Toutes les pages existantes restent lisibles en sombre.

## 8. Tests attendus
- `settings_repository_impl_test.dart` : `'returns system theme by default'`, `'persists and reads locale'`.
- `theme_controller_test.dart` : `'set updates state and saves preference'`.
- `locale_controller_test.dart` : `'null locale means device language'`.
- `settings_page_test.dart` : `'selecting English switches labels to English'`.

## 9. Questions de soutenance probables
- Pourquoi `shared_preferences` plutôt que Firestore seul pour la langue ?
- Pourquoi ces controllers ne sont-ils pas `autoDispose` ?
- Comment éviter le « flash » de thème au démarrage ?
