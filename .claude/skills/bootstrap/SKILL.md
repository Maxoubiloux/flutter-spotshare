---
name: bootstrap
description: Initialise le projet Flutter SpotShare de zéro (flutter create, dépendances, lints stricts, l10n, Drift, Firebase/FlutterFire, Functions, .gitignore, fichiers env). À lancer une seule fois via /bootstrap, ou pour vérifier/compléter une installation existante.
disable-model-invocation: true
argument-hint: "[org, ex: com.monequipe]"
---

# /bootstrap

Chaque étape est **idempotente** : vérifier ce qui existe déjà et ne rien écraser sans le dire. Exécuter depuis la racine du dépôt.

## 0. Prérequis
```bash
flutter --version && flutter doctor        # Flutter stable, Android SDK, Xcode (macOS)
firebase --version && node --version       # Firebase CLI, Node >= 20
dart pub global activate flutterfire_cli
```
Si `flutter` n'est pas trouvé : l'utilisateur doit ajouter `<flutter-sdk>/bin` au PATH. Ne pas continuer sans.

## 1. Création (dans le dépôt existant)
```bash
flutter create --org ${ARGUMENTS:-com.spotshare} --project-name spotshare --platforms android,ios .
```
Les fichiers existants (README, LICENSE, PDF) ne sont pas touchés. Supprimer ensuite le compteur de démo de `lib/main.dart` et de `test/widget_test.dart`.

## 2. Dépendances
```bash
flutter pub add flutter_riverpod go_router freezed_annotation json_annotation \
  drift drift_flutter path_provider path uuid \
  firebase_core firebase_auth google_sign_in cloud_firestore firebase_storage cloud_functions firebase_app_check \
  google_maps_flutter geolocator geoflutterfire_plus \
  image_picker image cached_network_image flutter_cache_manager \
  connectivity_plus share_plus app_links shared_preferences intl \
  'flutter_localizations:{"sdk":"flutter"}'
flutter pub add --dev build_runner freezed json_serializable drift_dev mocktail fake_cloud_firestore firebase_auth_mocks
```
En cas de conflit de versions : `flutter pub outdated` puis ajuster ; **ne jamais** utiliser `dependency_overrides` sans le documenter.

Dans `pubspec.yaml` : `flutter: { generate: true, uses-material-design: true }`.

## 3. analysis_options.yaml strict
```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    prefer_const_constructors: error
    prefer_const_constructors_in_immutables: error
    prefer_const_declarations: error
    prefer_const_literals_to_create_immutables: error
    use_build_context_synchronously: error
    avoid_print: error
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "lib/l10n/app_localizations*.dart"
    - build/**

linter:
  rules:
    - always_declare_return_types
    - avoid_dynamic_calls
    - cancel_subscriptions
    - close_sinks
    - directives_ordering
    - prefer_final_locals
    - prefer_single_quotes
    - require_trailing_commas
    - sort_child_properties_last
    - unawaited_futures
    - use_key_in_widget_constructors
    - use_super_parameters
```

## 4. Localisation
Créer `l10n.yaml` (voir le skill `ui-guidelines` §8), puis `lib/l10n/app_fr.arb` (template, avec `"@@locale": "fr"`) et `app_en.arb` contenant au moins `appTitle`. Lancer `flutter gen-l10n`.

## 5. Firebase
```bash
firebase login
firebase projects:list                       # ou créer le projet dans la console
flutterfire configure --project=<id> --platforms=android,ios
firebase init firestore storage functions emulators   # Functions : TypeScript, ESLint ; Emulators : auth, firestore, storage, functions, ui
```
- Remplacer les rules générées par celles du skill `firebase-backend` (jamais le mode test ouvert).
- `firebase.json` → `"emulators": { ..., "singleProjectMode": true }`, et `"host": "0.0.0.0"` pour les tests sur appareil physique.

## 6. Squelette `lib/`
Créer l'arborescence du skill `architecture` (`core/` + `features/`), `main.dart` (init Firebase, emulators si `USE_EMULATORS`, `ProviderScope`) et `app.dart` (`MaterialApp.router` avec thème, darkTheme, themeMode, locale, delegates). Ajouter `test/helpers/pump_app.dart` et `mocks.dart`.

## 7. Environnement et secrets
- `env/dev.example.json` : `{ "USE_EMULATORS": true, "FUNCTIONS_REGION": "europe-west1" }`. Copier en `env/dev.json` (gitignoré).
- `android/local.properties` : `MAPS_API_KEY=...` (déjà gitignoré par Flutter).
- `ios/Flutter/Secrets.xcconfig` (gitignoré), inclus depuis `Debug.xcconfig` et `Release.xcconfig`.
- `functions/.secret.local` pour l'émulateur.

Ajouter à `.gitignore` :
```
env/*.json
!env/*.example.json
coverage/
**/key.properties
*.jks
*.keystore
ios/Flutter/Secrets.xcconfig
functions/.secret.local
functions/lib/
firebase-debug.log
firestore-debug.log
ui-debug.log
emulator-data/
```

## 8. Plateformes
- Android : `minSdk 23` (exigé par plusieurs plugins Firebase), permissions localisation et caméra, `intent-filter` pour les deep links (`https://<domaine>/spot/*` + `autoVerify`).
- iOS : `platform :ios, '15.0'` dans le Podfile, clés `NS...UsageDescription`, `CFBundleLocalizations` (fr, en), Associated Domains pour les universal links, URL scheme Google Sign-In.

## 9. Validation
```bash
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze
flutter test
flutter run -d <device> --dart-define-from-file=env/dev.json
```
Terminer par un commit `chore: bootstrap flutter project with firebase and tooling` (après accord, via `/commit`).
