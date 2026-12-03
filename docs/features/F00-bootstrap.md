# F00 — Bootstrap du projet

> **Enablers** : aucun · **Débloque** : F01, F02, F04 · **Branche** : `feature/f00-bootstrap`
> **Skills à lire** : `bootstrap`, `firebase-backend`, `architecture`

## 1. Objectif & exigences du sujet
Créer un projet Flutter compilable sur Android et iOS, relié à Firebase, avec l'outillage qualité (lints stricts, codegen, l10n, émulateurs).
Exigences couvertes : application multiplateforme Android + iOS (§3.5), backend Firebase (§4), dépôt Git avec toutes ses dépendances (consignes).

## 2. Contrats fournis
- Package Dart nommé **`spotshare`** (imports `package:spotshare/...`).
- `lib/main.dart` : initialise Firebase, connecte les émulateurs si `USE_EMULATORS=true`, lance `ProviderScope(child: SpotShareApp())`.
- `lib/app.dart` : `SpotShareApp` (`ConsumerWidget`) qui retourne pour l'instant un `MaterialApp` minimal (F02 et F03 le complètent).
- `lib/firebase_options.dart` généré par FlutterFire (peut être committé, ce n'est pas un secret).
- Dossier `functions/` (TypeScript, Firebase Functions v2, région `europe-west1`) avec `src/index.ts` vide d'exports métier.
- `firestore.rules` et `storage.rules` en **deny-all** (les tickets suivants ajoutent leurs blocs).

## 3. Fichiers à créer
| Fichier | Rôle |
|---|---|
| `pubspec.yaml` | dépendances (liste du skill `bootstrap` §2) + `video_player`, `flutter: generate: true` |
| `analysis_options.yaml` | lints stricts (copie exacte du skill `bootstrap` §3) |
| `l10n.yaml` | config gen-l10n (skill `ui-guidelines` §8) |
| `lib/l10n/app_fr.arb`, `lib/l10n/app_en.arb` | clé `appTitle` uniquement |
| `lib/main.dart`, `lib/app.dart` | point d'entrée minimal |
| `lib/firebase_options.dart` | généré par `flutterfire configure` |
| `firebase.json`, `.firebaserc`, `firestore.indexes.json` | config Firebase + émulateurs (`auth 9099`, `firestore 8080`, `storage 9199`, `functions 5001`, `ui`), `"host": "0.0.0.0"`, `"singleProjectMode": true` |
| `firestore.rules`, `storage.rules` | deny-all + fonctions utilitaires (`signedIn`, `isSelf`, `validString`, `unchanged`) |
| `functions/package.json`, `functions/tsconfig.json`, `functions/src/index.ts` | squelette Functions (`initializeApp`, `setGlobalOptions({ region: 'europe-west1', maxInstances: 10 })`) |
| `env/dev.example.json`, `env/prod.example.json` | `{ "USE_EMULATORS": true, "FUNCTIONS_REGION": "europe-west1", "EMULATOR_HOST": "10.0.2.2", "DEEP_LINK_HOST": "spotshare.web.app" }` |
| `.gitignore` | ajouts du skill `bootstrap` §7 |
| `test/helpers/pump_app.dart` | extension `pumpApp` (skill `testing`) — sans thème ni l10n pour l'instant, complétée en F02 |
| `test/helpers/mocks.dart`, `test/helpers/fixtures.dart` | fichiers vides prêts à recevoir les mocks |
| `test/app_smoke_test.dart` | vérifie que `SpotShareApp` se construit |

Plateformes :
- Android : `minSdk 23`, `MAPS_API_KEY` lu depuis `local.properties` via `manifestPlaceholders` (balise `meta-data` posée maintenant, utilisée en F22).
- iOS : `platform :ios, '15.0'`, `CFBundleLocalizations` (fr, en), `ios/Flutter/Secrets.xcconfig` gitignoré + `Secrets.example.xcconfig` committé.

## 4. Backend
- Projet Firebase créé dans la console ; Auth (email + Google), Firestore (europe-west1), Storage activés.
- **Ne pas** lancer `firebase deploy`.

## 5. Clés ARB
`appTitle` : « SpotShare » / « SpotShare ».

## 6. Étapes (1 commit chacune)
1. `flutter create --org com.spotshare --project-name spotshare --platforms android,ios .` puis nettoyer le compteur de démo → `chore: create flutter project`
2. Ajouter les dépendances et `analysis_options.yaml` → `chore: add dependencies and strict lints`
3. `l10n.yaml` + ARB minimaux + `flutter gen-l10n` → `chore: configure localization generation`
4. `flutterfire configure` + `firebase init firestore storage functions emulators`, rules deny-all → `chore: configure firebase project and emulators`
5. `main.dart` (init Firebase + émulateurs), `app.dart`, fichiers `env/*.example.json`, `.gitignore` → `chore: add app entry point and environment files`
6. Config Android/iOS (minSdk, Podfile, placeholders Maps, localisations iOS) → `chore: configure android and ios platforms`
7. Helpers de test + smoke test → `test: add test helpers and app smoke test`

Code attendu pour les émulateurs dans `main.dart` :
```dart
const useEmulators = bool.fromEnvironment('USE_EMULATORS');
const emulatorHost = String.fromEnvironment('EMULATOR_HOST', defaultValue: '10.0.2.2');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode && useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
    await FirebaseStorage.instance.useStorageEmulator(emulatorHost, 9199);
    FirebaseFunctions.instanceFor(region: 'europe-west1').useFunctionsEmulator(emulatorHost, 5001);
  }
  runApp(const ProviderScope(child: SpotShareApp()));
}
```
(F01 ajoutera l'override de `sharedPreferencesProvider` dans ce `ProviderScope`.)

## 7. Critères d'acceptation
- [ ] `flutter run --dart-define-from-file=env/dev.json` démarre sur un émulateur Android **et** sur iOS (ou un appareil physique).
- [ ] `firebase emulators:start` démarre les 4 émulateurs + UI.
- [ ] `npm --prefix functions run build` et `run lint` passent.
- [ ] `flutter analyze --fatal-infos` et `flutter test` verts.
- [ ] Aucun fichier `env/*.json` (hors `*.example.json`), `local.properties` ou `Secrets.xcconfig` committé.

## 8. Tests attendus
- `test/app_smoke_test.dart` : `'SpotShareApp builds without throwing'`.

## 9. Questions de soutenance probables
- Pourquoi `firebase_options.dart` n'est-il pas un secret ?
- Comment l'app sait-elle qu'elle doit parler aux émulateurs ? (`--dart-define-from-file`, `bool.fromEnvironment`)
- Pourquoi `prefer_const_constructors` est-il en erreur dans `analysis_options.yaml` ?
