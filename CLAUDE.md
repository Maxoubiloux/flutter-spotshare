# SpotShare — contexte projet pour Claude Code

Application sociale mobile (Android + iOS) de découverte et de partage de « spots » : cafés, points de vue, street art, restaurants, parcs.
Équipe de 3 développeurs. Rendu le **01/01/2027 à 20h00**. La soutenance comprend une démo de 3 min sur un appareil physique, puis 12 min de questions où le code est modifié en direct.
**Chaque ligne de code doit pouvoir être expliquée par un membre de l'équipe** : privilégier un code simple, explicite et commenté là où l'intention n'est pas évidente.

## Les 6 axes fonctionnels (à répartir équitablement)
1. **Auth & Profil** : email/mot de passe et Google (OAuth), édition du profil (avatar, bio, préférences), dashboard avec mes spots et mes favoris.
2. **Feed immersif** : `PageView` vertical plein écran (photos et vidéos courtes) ; notation, commentaires et favoris directement sur la carte du feed ; vue carte secondaire avec filtre de proximité.
3. **Fiche spot** : titre, description, catégorie, adresse, note moyenne, tags ; carrousel d'images swipe + plein écran zoomable ; avis.
4. **Création / édition** : formulaire avec validation en temps réel ; photo (caméra ou galerie) avec prévisualisation et annotation au doigt ; localisation GPS ou recherche d'adresse.
5. **Social & partage** : likes, commentaires, deep links et share sheet natif.
6. **Offline** : cache de consultation (données et images), base locale, capture hors ligne avec synchronisation différée automatique.

## Stack (décisions figées)
| Besoin | Choix |
|---|---|
| État | `flutter_riverpod` 3 : `Notifier` / `AsyncNotifier` / `StreamNotifier` écrits à la main (pas de codegen de providers) |
| Navigation | `go_router` (routes typées par constantes, redirect selon l'état d'auth, deep links) |
| Modèles | `freezed` (entités, états) + `json_serializable` (DTO) |
| Base locale | `drift` (SQLite) : cache + table outbox `pending_ops` |
| Backend | Firebase : Auth, Cloud Firestore, Storage, Cloud Functions (TypeScript, v2), App Check |
| Carte | `google_maps_flutter` + clustering ; géocodage et Places **via Cloud Function** (clé jamais dans le client) |
| Géoloc | `geolocator`, requêtes de proximité par geohash (`geoflutterfire_plus`) |
| Médias | `image_picker`, `cached_network_image`, `CustomPainter` pour l'annotation |
| Réseau | `connectivity_plus` (+ test d'accès réel) |
| Partage | `share_plus`, `app_links` |
| i18n | `flutter_localizations` + `gen-l10n` (ARB FR/EN), langue persistée dans `shared_preferences` |
| Tests | `flutter_test`, `mocktail`, `fake_cloud_firestore`, `firebase_auth_mocks`, Drift en mémoire |

## Commandes essentielles
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed / json / drift
flutter gen-l10n                                           # chaînes ARB
dart format lib test
flutter analyze --fatal-infos
dart run .claude/scripts/check_build_length.dart lib       # build() <= 80 lignes
flutter test --coverage
firebase emulators:start --import ./emulator-data --export-on-exit
flutter run --dart-define-from-file=env/dev.json
flutter build apk --release --dart-define-from-file=env/prod.json
```
Pipeline complet : `powershell -ExecutionPolicy Bypass -File .claude/scripts/check.ps1` (Windows) ou `bash .claude/scripts/check.sh` (macOS/Linux), ou `/check`.

## Règles d'or (non négociables, auditées à la notation)
1. **Clean Architecture** par feature : `presentation` → `domain` ← `data`. Le **domain n'importe ni Flutter, ni Firebase, ni Drift**. Les repositories sont des interfaces dans le domain, implémentées dans data.
2. **Aucun `build()` de plus de 80 lignes** : extraire des `StatelessWidget` (pas de méthodes `_buildXxx()` qui retournent des widgets).
3. **`const` partout** où c'est possible (constructeurs, listes, `EdgeInsets`, `SizedBox`, `Text` statiques).
4. **Pas de `setState` global** : `setState` est toléré uniquement pour un état éphémère purement visuel dans un petit widget feuille. Tout état métier passe par Riverpod, et les rebuilds restent chirurgicaux (`select`, `Consumer` local).
5. **États asynchrones explicites** : `AsyncValue` (switch exhaustif loading/data/error) ou classe `sealed` avec Initial/Loading/Data/Error.
6. **Aucune clé d'API ni secret dans `lib/`** : les secrets restent dans les Cloud Functions (`defineSecret`). La seule clé client est la clé Maps SDK, restreinte au package et au bundle ID.
7. **Toute chaîne affichée passe par les ARB** (`context.l10n.xxx`), en FR et EN.
8. **Material 3**, thème clair et sombre, `SafeArea`, layout adaptatif téléphone/tablette.
9. **Hero** entre feed/carte et fiche ; `AnimatedSwitcher` pour les transitions d'état ; `CachedNetworkImage` avec `memCacheWidth`.
10. **Tests** : chaque use case, repository et notifier a son test unitaire ; widgets critiques (fiche, formulaire, carte) testés.
11. **Git** : Conventional Commits atomiques, une branche `feature/...` par tâche, PR relue par un pair. Ne jamais committer `env/*.json` (sauf `*.example.json`), `key.properties`, keystores.

## Arborescence cible
```
lib/
  main.dart, app.dart                # ProviderScope, MaterialApp.router
  core/{error,network,router,theme,l10n,database,di,utils,widgets}
  features/<feature>/
    domain/{entities,repositories,usecases}
    data/{dtos,mappers,datasources,repositories}
    presentation/{pages,widgets,controllers}
  l10n/app_fr.arb, app_en.arb
test/   (miroir de lib/)   functions/ (TS)   firestore.rules   storage.rules
```
Features : `auth`, `profile`, `feed`, `spot_detail`, `spot_editor`, `map`, `social`, `sync`, `settings`.

## Skills disponibles (`.claude/skills/`)
Savoir :
- `architecture` : couches, templates de feature
- `riverpod-state` : providers, rebuilds, AsyncValue
- `firebase-backend` : modèle Firestore, rules, Functions
- `offline-sync` : Drift, outbox, synchronisation
- `ui-guidelines` : M3, responsive, animations, l10n, perf
- `media-annotation` : capture, dessin, export
- `maps-geoloc` : carte, clustering, proximité, géocodage
- `testing` : unit/widget/rules, mocks, overrides

Commandes :
- `/bootstrap`, `/check`, `/new-feature`, `/gen`, `/commit`, `/build-release`, `/firebase-emulators`, `/readme-deliverable`, `/defense-prep`

Agent : `spotshare-reviewer`, audit de conformité avant chaque PR.

## Façon de travailler
- Avant d'écrire une feature, lire le skill concerné et respecter la structure `architecture`.
- Après toute modification Dart : `/check` (au minimum `flutter analyze` + tests de la feature).
- Après une modification de modèle freezed, DTO ou table Drift : `/gen`.
- Ne jamais lancer `firebase deploy` ni `git push` sans accord explicite.
- Code, identifiants et commits en anglais ; docs et README en français.
