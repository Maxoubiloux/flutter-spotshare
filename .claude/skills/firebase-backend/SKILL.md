---
name: firebase-backend
description: Backend Firebase de SpotShare — Auth (email + Google, session), modèle de données Firestore, règles de sécurité Firestore/Storage, Cloud Functions TypeScript (agrégats, proxy géocodage, secrets), App Check. À utiliser pour toute lecture/écriture Firestore, règle, Function ou question de sécurité des clés.
---

# Firebase — SpotShare

## Mise en place (une fois)
```bash
npm i -g firebase-tools            # CLI
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=<project-id> --platforms=android,ios   # génère lib/firebase_options.dart
firebase init firestore functions storage emulators                     # functions: TypeScript + ESLint
```
`firebase_options.dart` n'est **pas** un secret : il peut être committé. Sa sécurité repose sur les rules et sur App Check.

Packages Flutter : `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore`, `firebase_storage`, `cloud_functions`, `firebase_app_check`.

## Auth
- Email/mot de passe : `createUserWithEmailAndPassword`, `signInWithEmailAndPassword`, `sendPasswordResetEmail`.
- Google (OAuth) : `google_sign_in`, puis `GoogleAuthProvider.credential(idToken:)` et `signInWithCredential`. Côté Android : SHA-1/SHA-256 debug **et** release dans la console. Côté iOS : `REVERSED_CLIENT_ID` dans `Info.plist`.
- **Session** : Firebase persiste le token (JWT rafraîchi automatiquement) sur mobile. L'app expose `authStateChanges()` via un `StreamProvider<AppUser?>` ; `go_router` le consomme dans `redirect` (avec `refreshListenable`) pour protéger les routes.
- À la première connexion, créer `users/{uid}` (Function `onUserCreated` ou création client protégée par les rules).
- Mapper les `FirebaseAuthException.code` (`invalid-credential`, `email-already-in-use`, `weak-password`, `network-request-failed`) en `AuthFailure` puis en messages l10n.

## Modèle de données
Voir [references/data-model.md](references/data-model.md). Principes :
- Les compteurs dénormalisés (`likesCount`, `ratingAvg`, `ratingCount`, `commentsCount`) sont **écrits uniquement par les Functions**.
- Les IDs de spots sont générés côté client (uuid v4). L'écriture est ainsi idempotente, ce qui est indispensable pour la synchronisation offline.
- `createdAt`/`updatedAt` via `FieldValue.serverTimestamp()`.
- Le feed est paginé (`limit` + `startAfterDocument`), et les index composites sont déclarés dans `firestore.indexes.json`.

## Règles de sécurité
Fichiers complets : [references/firestore-rules.md](references/firestore-rules.md). Principes :
- Deny by default ; `request.auth != null` pour toute lecture.
- Le propriétaire seul peut modifier ou supprimer (`resource.data.authorId == request.auth.uid`).
- Validation du schéma : `keys().hasOnly`, types, tailles.
- Interdiction pour le client de toucher aux compteurs.
- Une note par utilisateur et par spot : doc `ratings/{uid}`.
- Storage : images uniquement (`contentType.matches('image/.*')`), moins de 5 Mo, chemin `spots/{uid}/...` écrit par `uid` uniquement.
- **Tester les rules** sur l'émulateur (voir le skill `testing`).

## Cloud Functions (TypeScript, v2)
Détails : [references/functions.md](references/functions.md).
| Function | Type | Rôle |
|---|---|---|
| `onRatingWritten` | `onDocumentWritten('spots/{id}/ratings/{uid}')` | recalcule `ratingAvg`/`ratingCount` en transaction |
| `onLikeWritten` | `onDocumentWritten('spots/{id}/likes/{uid}')` | incrémente/décrémente `likesCount` |
| `onCommentCreated` | `onDocumentCreated` | `commentsCount`, modération simple |
| `geocode` | `onCall` + App Check | adresse → lat/lng (API Geocoding) avec **clé en secret** |
| `reverseGeocode` | `onCall` | lat/lng → adresse lisible |
| `placesAutocomplete` | `onCall` | suggestions pour la recherche d'adresse |
| `onSpotDeleted` | trigger | nettoyage Storage et sous-collections |

**Masquage des clés** : `defineSecret('MAPS_API_KEY')` puis `firebase functions:secrets:set MAPS_API_KEY`. La clé n'apparaît ni dans le dépôt ni dans l'APK. Côté Flutter : `FirebaseFunctions.instanceFor(region: 'europe-west1').httpsCallable('geocode')`.

## Emulators (dev et tests)
En debug, connecter avant tout usage :
```dart
if (kDebugMode && const bool.fromEnvironment('USE_EMULATORS')) {
  final host = defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : 'localhost';
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
  await FirebaseStorage.instance.useStorageEmulator(host, 9199);
  FirebaseFunctions.instanceFor(region: 'europe-west1').useFunctionsEmulator(host, 5001);
}
```
Sur un appareil physique, remplacer `host` par l'IP LAN du PC et lancer les émulateurs avec `"host": "0.0.0.0"` dans `firebase.json`. Commandes : skill `/emulators`.

## Persistance Firestore
Le cache Firestore natif est activé par défaut sur mobile. On garde néanmoins **Drift comme source de vérité de l'UI** (voir `offline-sync`) pour un contrôle explicite : outbox, photos en attente, indicateurs « en attente de synchro ».

## Checklist sécurité avant rendu
- [ ] Aucune règle `allow read, write: if true;` ni `if request.time < ...` (règle de test par défaut)
- [ ] Rules testées sur l'émulateur (création, update interdit à un autre utilisateur, compteurs refusés)
- [ ] App Check activé (Play Integrity / DeviceCheck ; provider debug en dev)
- [ ] Clé Maps SDK restreinte (package + SHA-1 / bundle ID) ; clés Geocoding/Places **uniquement** en secret de Function
- [ ] `env/*.json`, `key.properties`, `.secret.local` dans `.gitignore`
