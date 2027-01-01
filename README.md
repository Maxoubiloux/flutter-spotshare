# SpotShare

Application sociale mobile (Android et iOS) pour découvrir et partager des « spots » : cafés, points de vue, street art, restaurants, parcs. Le feed est immersif, chaque spot se note et se commente, et tout reste utilisable sans réseau.

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter) ![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart) ![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage%20%7C%20Functions-FFCA28?logo=firebase) ![Licence](https://img.shields.io/badge/licence-MIT-green)

## Sommaire
1. [Fonctionnalités](#fonctionnalités)
2. [Captures d'écran](#captures-décran)
3. [Architecture](#architecture)
4. [Modèle de données](#modèle-de-données)
5. [Répartition des tâches](#répartition-des-tâches)
6. [Installation et build](#installation-et-build)
7. [Variables d'environnement et secrets](#variables-denvironnement-et-secrets)
8. [Choix techniques](#choix-techniques)
9. [Tests et qualité](#tests-et-qualité)
10. [Sécurité](#sécurité)
11. [Performance](#performance)
12. [Licence](#licence)

## Fonctionnalités

| Axe | Contenu |
|---|---|
| **Auth et profil** | Email/mot de passe et Google ; avatar, bio ; tableau de bord « Mes spots / Mes favoris » ; thème et langue persistés |
| **Feed immersif** | Défilement vertical plein écran, photos et vidéos courtes ; like, note, commentaire et partage sur la carte ; filtre par catégorie |
| **Carte** | Marqueurs regroupés (clustering), filtre de proximité, aperçu du spot, vue liste |
| **Fiche spot** | Description, catégorie, adresse, tags, note moyenne ; carrousel et plein écran zoomable (×4) ; avis |
| **Création et édition** | Validation en temps réel ; caméra ou galerie ; annotation au doigt ; position GPS ou recherche d'adresse |
| **Social et partage** | Likes, commentaires, notes ; share sheet natif ; deep links `spotshare://spot/<id>` et `https://` |
| **Hors ligne** | Spots et images en cache ; création, modification, likes, commentaires et notes sans réseau, envoyés automatiquement au retour de la connexion |

L'interface est en français et en anglais, en thème clair et sombre, sur téléphone et tablette.

> Les liens `https://` ne s'ouvrent directement dans l'app qu'une fois `hosting/` déployé avec la vraie empreinte Android et le Team ID Apple. Le schéma `spotshare://` fonctionne sans cette étape.

## Captures d'écran

🚧 Captures à ajouter dans `docs/screenshots/` : feed, fiche, création et annotation, carte, profil, chacun en clair et en sombre, plus une vue tablette.

```bash
flutter screenshot -d <appareil> -o docs/screenshots/feed_light.png
```

## Architecture

Clean Architecture, organisée par feature. Le `domain` est en Dart pur : il n'importe ni Flutter, ni Firebase, ni Drift.

```mermaid
flowchart LR
  subgraph presentation
    UI[Widgets] --> C[Notifiers Riverpod]
  end
  subgraph domain
    UC[Use cases] --> R{{Interfaces de repository}}
  end
  subgraph data
    RI[Repositories]
    H[SyncService et handlers]
  end
  C --> UC
  RI -. implémente .-> R
  RI --> L[(Drift / SQLite)]
  RI --> F[(Firestore)]
  RI --> CF[[Cloud Functions]]
  L -- outbox --> H
  H --> F
  H --> S[(Storage)]
```

```
lib/
  main.dart, app.dart
  core/       erreurs, réseau, routeur, thème, base locale, deep links, widgets communs
  features/<feature>/{domain,data,presentation}
  l10n/       chaînes FR et EN
functions/    Cloud Functions (TypeScript)
rules-test/   tests des règles de sécurité
hosting/      page de repli et vérification des liens
docs/         fiches des tickets, script de démo
```

Features : `auth`, `profile`, `settings`, `feed`, `spot_detail`, `spot_editor`, `map`, `social`, `sync`, et quatre modules partagés : `spot`, `location`, `media`, `annotation`.

### Fonctionnement hors ligne

L'interface lit les spots **toujours dans Drift**, jamais directement dans Firestore.

```mermaid
sequenceDiagram
  participant U as Interface
  participant R as Repository
  participant D as Drift
  participant S as SyncService
  participant F as Firebase
  U->>R: créer un spot
  R->>D: spot « en attente » + action dans l'outbox (une transaction)
  R-->>U: succès immédiat
  D-->>U: le spot apparaît avec son badge
  Note over S: retour du réseau, reprise de l'app ou nouvelle écriture
  S->>D: action la plus ancienne
  S->>F: photos, puis document (même id)
  S->>D: badge retiré, action supprimée
```

- **Ordre** : une action à la fois, de la plus ancienne à la plus récente. Un like ne part jamais avant la création de son spot.
- **Pas de doublon** : les identifiants sont générés sur l'appareil, et chaque envoi vérifie d'abord si le document existe.
- **Échec réseau** : nouvel essai après 2, 4, 8… secondes, 5 minutes au plus.
- **Refus du serveur** : l'utilisateur choisit « Réessayer » ou « Abandonner ».
- **Conflits** : la dernière écriture reçue l'emporte. Une ligne en attente n'est jamais écrasée par un rafraîchissement.
- **Limites** : supprimer un spot demande du réseau, et un spot en attente se modifie seulement après son envoi.

## Modèle de données

```mermaid
classDiagram
  class UserProfile { uid; displayName; bio; avatarUrl; locale; themeMode; spotsCount }
  class Spot { id; authorId; title; description; category; tags; address; lat; lng; photoUrls; videoUrl; ratingAvg; likesCount; isPendingSync }
  class Review { userId; value; comment; createdAt }
  class Comment { id; authorId; text; createdAt; isPendingSync }
  class FavoriteSpot { spotId; title; thumbUrl; createdAt }
  class PendingOp { id; type; entityId; uid; payload; attempts; createdAt }
  UserProfile "1" --> "*" Spot : crée
  UserProfile "1" --> "*" FavoriteSpot : enregistre
  Spot "1" --> "*" Review
  Spot "1" --> "*" Comment
  PendingOp ..> Spot : à envoyer
```

```
users/{uid}
  favorites/{spotId}        copie privée des spots aimés
spots/{spotId}
  likes/{uid}               un document par utilisateur
  ratings/{uid}             une note par utilisateur
  comments/{commentId}
```

Les compteurs (`likesCount`, `commentsCount`, `ratingAvg`, `ratingCount`, `spotsCount`) sont écrits uniquement par les Cloud Functions. Dans Storage : `spots/{uid}/{spotId}/…` et `avatars/{uid}/avatar.jpg`.

## Répartition des tâches

| Membre | Compte Git | Tickets | Commits |
|---|---|---|---|
| **Baptiste** | bmgla / Garenteeh | F00 à F05 (socle, thème, routeur, base locale, contrat Spot), F11 profil, F12 réglages, F14 likes, F16 notes, F17 tableau de bord, F23 partage, F32 annotation, F34 hors ligne, F40 règles, F41 rendu | 85 |
| **Maxence** | Maxoubiloux | F10 authentification, F13 repository Spot, F20 feed, F22 carte, F30 localisation, F31 capture photo, F33 éditeur de spot | 52 |
| **Cyprien** | Mirage / CyprienDev | F15 commentaires, F21 fiche spot | 17 |

Commits hors merges sur `develop`, au 31/12/2026 (`git shortlog -sn --no-merges`). Le détail des tickets est dans [docs/features](docs/features/README.md).

## Installation et build

### Prérequis

| Outil | Version |
|---|---|
| Flutter | 3.50.1 (Dart 3.14) |
| Android SDK | plateforme 37 |
| JDK | 17 ou plus pour Android ; 21 ou plus pour les émulateurs Firebase |
| Node.js | 22 |
| Firebase CLI | 15 |
| Xcode et CocoaPods | pour iOS, sur macOS |

### 1. Récupérer le projet

```bash
git clone https://github.com/Maxoubiloux/flutter-spotshare.git
cd flutter-spotshare
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

### 2. Configurer

```bash
cp env/dev.example.json env/dev.json
cp env/prod.example.json env/prod.json
```

- Android : ajouter `MAPS_API_KEY=<clé>` dans `android/local.properties`.
- iOS : copier `ios/Flutter/Secrets.example.xcconfig` en `Secrets.xcconfig` et y mettre la clé.
- Pour un autre projet Firebase : `flutterfire configure`.
- Connexion Google : déclarer les empreintes SHA-1 et SHA-256 dans la console Firebase, puis télécharger à nouveau `google-services.json`. Sur iOS, ajouter aussi le `REVERSED_CLIENT_ID` aux schémas d'URL de `Info.plist`.

### 3. Lancer avec les émulateurs

```bash
(cd functions && npm ci && npm run build)
firebase emulators:start
dart run tool/seed_emulator.dart
flutter run --dart-define-from-file=env/dev.json
```

La deuxième commande reste ouverte : lancer les suivantes dans un autre terminal. Sur un téléphone physique, `EMULATOR_HOST` doit être l'adresse IP de l'ordinateur.

### 4. Build release

Android : créer un keystore hors du dépôt, puis copier `android/key.properties.example` en `android/key.properties` et le remplir. Sans ce fichier, l'APK est signé avec la clé de debug et ne doit pas être diffusé.

```bash
flutter build apk --release --split-per-abi --dart-define-from-file=env/prod.json
```

iOS, sur macOS, après avoir choisi l'équipe de signature dans Xcode :

```bash
flutter build ipa --release --dart-define-from-file=env/prod.json
```

Mise en ligne du backend :

```bash
firebase functions:secrets:set MAPS_API_KEY
firebase deploy --only firestore,storage,functions,hosting
```

Avant de déployer `hosting`, remplacer les valeurs `REPLACE_WITH_…` dans `hosting/.well-known/`.

## Variables d'environnement et secrets

| Variable | Rôle | Où | Exemple |
|---|---|---|---|
| `USE_EMULATORS` | Utiliser les émulateurs (builds debug seulement) | `env/*.json` | `true` |
| `EMULATOR_HOST` | Adresse des émulateurs | `env/*.json` | `10.0.2.2` |
| `DEEP_LINK_HOST` | Domaine des liens partagés | `env/*.json`, `android/app/build.gradle.kts`, `Runner.entitlements` | `esgi-spotshare.web.app` |
| `MAPS_API_KEY` (client) | Afficher la carte | `android/local.properties`, `ios/Flutter/Secrets.xcconfig` | clé restreinte au package et au bundle ID |
| `MAPS_API_KEY` (serveur) | Géocodage | secret Cloud Functions ; en local, `functions/.secret.local` | jamais dans l'app |
| `storeFile`, `storePassword`, `keyAlias`, `keyPassword` | Signature Android | `android/key.properties` | voir le fichier `.example` |

Aucun de ces fichiers n'est versionné. La clé de géocodage reste côté serveur parce qu'une clé placée dans l'application peut être extraite de l'APK et utilisée à nos frais.

## Choix techniques

| Besoin | Package | Pourquoi | Alternative écartée |
|---|---|---|---|
| État | `flutter_riverpod` 3.5 | Testable sans contexte, rebuilds ciblés avec `select` | BLoC : plus de code pour le même résultat |
| Navigation | `go_router` 18.1 | Redirection selon la session, deep links | Navigator 1 : pas d'URL |
| Modèles | `freezed` 4.0 | Entités immuables, `copyWith`, égalité | Classes manuelles |
| Base locale | `drift` 2.35 | SQL typé, flux réactifs, transactions | Hive : pas de requêtes SQL |
| Backend | Firebase | Auth, temps réel, stockage et fonctions intégrés | Serveur dédié : trop long à maintenir |
| Carte | `google_maps_flutter` 2.20 | Clustering natif | `flutter_map` : clustering à ajouter |
| Proximité | `geolocator` 14, `geoflutterfire_plus` 0.0.34 | GPS et requêtes par geohash | Charger tous les spots |
| Images | `cached_network_image` 4.1 | Cache disque, décodage à la taille affichée | `Image.network` |
| Photo | `image_picker` 1.2, `image` 4.13, `CustomPainter` | Capture, compression, annotation sans dépendance de plus | Éditeur tiers |
| Réseau | `connectivity_plus` 7.3 et test DNS | Un Wi-Fi connecté n'a pas toujours Internet | Type de réseau seul |
| Partage | `share_plus` 13.3, `app_links` 7.2 | Share sheet natif, liens entrants | Firebase Dynamic Links, arrêté |
| Préférences | `shared_preferences` 2.5 | Lecture immédiate au démarrage, sans flash de thème | Firestore seul : indisponible hors ligne |

## Tests et qualité

```bash
flutter test --coverage
npm --prefix functions test
(cd rules-test && npm ci)
firebase emulators:exec --project demo-spotshare --only firestore,storage "npm --prefix rules-test test"
```

- **357 tests Flutter** : use cases, repositories sur base Drift en mémoire, notifiers, widgets, et un scénario complet de synchronisation.
- **Couverture** : 91 % sur `domain/` et `data/`, 81 % au total, hors code généré.
- **68 tests de règles** Firestore et Storage sur émulateur, **11 tests** des Cloud Functions.
- Analyse stricte sans avertissement, et aucun `build()` de plus de 80 lignes (script dédié).
- GitHub Actions rejoue ces contrôles sur `main` et `develop`.

Tout lancer d'un coup : `powershell -ExecutionPolicy Bypass -File .claude/scripts/check.ps1` sous Windows, `bash .claude/scripts/check.sh` ailleurs.

## Sécurité

- **Règles Firestore et Storage** : accès réservé aux utilisateurs connectés, chacun n'écrit que ses données, champs et tailles contrôlés, tout le reste refusé par défaut.
- **Compteurs protégés** : un client ne peut modifier ni les likes ni les moyennes.
- **App Check** exigé par les fonctions de géocodage.
- **Deep links** : seule la forme `/spot/<id>` est acceptée.

## Performance

- Images décodées à leur taille d'affichage et `RepaintBoundary` autour des cartes du feed.
- Listes et grilles construites à la demande.
- Chaque bouton social observe ses propres données : un like ne reconstruit pas la carte.

🚧 Mesures DevTools en mode profile sur appareil physique à ajouter.

## Licence

[MIT](LICENSE)
