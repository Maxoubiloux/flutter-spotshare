# Fiches features SpotShare

Ce dossier découpe le sujet SpotShare en **tickets autonomes**. Chaque fiche se suffit à elle-même : un développeur ou un agent (par exemple Claude Haiku 5.5 en effort medium) peut l'exécuter sans décision d'architecture à prendre. Les noms de types, providers, routes et fichiers sont **identiques d'une fiche à l'autre** : ne pas les renommer.

## Notion d'enabler
Un **enabler** est un ticket obligatoire avant de commencer un autre ticket. Exemple : `F13 ← F04, F05` signifie qu'on ne démarre F13 qu'une fois F04 **et** F05 mergés dans `main`.

Le `FakeSpotRepository` livré par F05 permet de construire tout l'affichage (feed, fiche, carte) sans attendre le vrai repository (F13).

## Index des tickets

| Ticket | Titre | Axe du sujet | Enablers |
|---|---|---|---|
| [F00](F00-bootstrap.md) | Bootstrap du projet (Flutter, Firebase, outillage) | socle | — |
| [F01](F01-core-foundations.md) | Fondations `core` (Result/Failure, DI, réseau, utils) | socle | F00 |
| [F02](F02-theme-l10n.md) | Thème Material 3, localisation FR/EN, widgets communs | socle, §3.5 | F00 |
| [F03](F03-router-shell.md) | Routeur go_router et shell de navigation | socle | F01, F02 |
| [F04](F04-local-database.md) | Base locale Drift | 2.6 | F00 |
| [F05](F05-spot-contract.md) | Contrat Spot (entité, repository, fake) | socle | F01 |
| [F10](F10-auth.md) | Authentification email + Google | 2.1 | F03 |
| [F11](F11-profile.md) | Profil utilisateur (avatar, bio, préférences) | 2.1 | F10 |
| [F12](F12-settings.md) | Réglages thème et langue persistés | §3.5 | F02, F11 |
| [F13](F13-spot-repository.md) | Repository Spot réel (Firestore + cache Drift) | 2.6 | F04, F05 |
| [F14](F14-likes-favorites.md) | Likes / favoris | 2.5 | F05, F10 |
| [F15](F15-comments.md) | Commentaires | 2.5 | F05, F10 |
| [F16](F16-ratings.md) | Notes et avis | 2.2, 2.3 | F05, F10 |
| [F17](F17-dashboard.md) | Tableau de bord (mes spots, mes favoris) | 2.1 | F11, F13, F14 |
| [F20](F20-feed.md) | Feed vertical immersif | 2.2 | F03, F05, F14, F15, F16 |
| [F21](F21-spot-detail.md) | Fiche spot | 2.3 | F03, F05, F14, F15, F16 |
| [F22](F22-map.md) | Carte, clustering et proximité | 2.2 | F21, F30 |
| [F23](F23-share-deeplinks.md) | Partage et deep links | 2.5 | F21 |
| [F30](F30-location-geocoding.md) | Localisation GPS et géocodage via Cloud Function | 2.4, §4.3 | F01 |
| [F31](F31-media-capture.md) | Capture photo, compression, upload | 2.4 | F01, F02 |
| [F32](F32-photo-annotation.md) | Annotation de photo au doigt | 2.4 | F31 |
| [F33](F33-spot-editor.md) | Formulaire de création / édition de spot | 2.4 | F10, F13, F30, F32 |
| [F34](F34-offline-sync.md) | Outbox et synchronisation différée | 2.6 | F14, F15, F16, F33 |
| [F40](F40-security-rules.md) | Règles de sécurité complètes et tests de règles | §4.2 | F11, F14, F15, F16, F33 |
| [F41](F41-release-readme.md) | Build release et README livrable | livrables | tous les autres |

## Graphe d'enablers

```mermaid
graph LR
  F00 --> F01 & F02 & F04
  F01 --> F03 & F05 & F30 & F31
  F02 --> F03 & F31 & F12
  F03 --> F10 & F20 & F21
  F04 --> F13
  F05 --> F13 & F14 & F15 & F16 & F20 & F21
  F10 --> F11 & F14 & F15 & F16 & F33
  F11 --> F12 & F17 & F40
  F13 --> F17 & F33
  F14 --> F17 & F20 & F21 & F34 & F40
  F15 --> F20 & F21 & F34 & F40
  F16 --> F20 & F21 & F34 & F40
  F21 --> F22 & F23
  F30 --> F22 & F33
  F31 --> F32
  F32 --> F33
  F33 --> F34 & F40
```

Chemin critique : F00 → F01 → F03 → F10 → F14/F15/F16 → F21 → F22. Tout ce qui n'est pas sur ce chemin peut avancer en parallèle.

## Conventions communes (valables pour toutes les fiches)

### Arborescence
- Feature-first puis couches : `lib/features/<feature>/{domain,data,presentation}` (voir `.claude/skills/architecture/references/folder-structure.md`).
- **`lib/features/spot/`** est le « noyau partagé » : entité `Spot`, `SpotRepository`, ses implémentations. Les features `feed`, `spot_detail`, `map`, `spot_editor`, `profile` l'importent (domain → domain autorisé).
- En plus des features listées dans `CLAUDE.md`, les fiches introduisent quatre features techniques partagées : `location` (GPS + géocodage, F30), `media` (capture et upload, F31), `annotation` (dessin sur photo, F32) et `spot` (ci-dessus).
- `test/` est le miroir exact de `lib/`.

### Git
- Une branche par ticket : `feature/f<numéro>-<nom-court>` (ex. `feature/f14-likes`).
- Une étape de la fiche = un commit Conventional Commits (message suggéré dans chaque fiche, en anglais).
- PR vers `main` relue par un autre membre de l'équipe. L'auteur de la PR lance `/check` avant de la demander.

### Fichiers partagés (risque de conflit)
- **ARB** (`lib/l10n/app_fr.arb`, `app_en.arb`) : préfixer chaque clé par la feature (`feedEmpty`, `authSignIn`…) et ajouter ses clés dans un bloc groupé. Toujours FR **et** EN dans le même commit, puis `flutter gen-l10n`.
- **Routes** (`lib/core/router/routes.dart`) : toutes les constantes sont déclarées dès F03 ; les tickets suivants remplacent seulement la page placeholder dans `app_router.dart`.
- **`firestore.rules`** : chaque ticket ajoute uniquement son bloc `match`. F40 consolide et teste.
- **`functions/src/index.ts`** : une ligne `export` par Function, ajoutée par le ticket qui la crée.

### Définition de « terminé » (DoD) commune
Chaque fiche ajoute ses critères propres ; ceux-ci s'appliquent toujours :
- [ ] Aucun import `package:flutter`, `cloud_firestore`, `firebase_*`, `drift` dans un dossier `domain/`.
- [ ] Toute écriture passe par un use case testé ; le repository impl convertit les exceptions en `Failure`.
- [ ] Aucun `build()` de plus de 80 lignes (`dart run .claude/scripts/check_build_length.dart lib`) ; sous-arbres extraits en `StatelessWidget`, jamais en méthodes `_buildX()`.
- [ ] `const` partout où c'est possible ; `flutter analyze --fatal-infos` sans avertissement.
- [ ] États asynchrones : `AsyncValue` consommé par `switch` exhaustif, ou classe `sealed` Initial/Loading/Success/Failure pour les soumissions.
- [ ] Pas de `setState` pour un état métier ; rebuilds limités (`select`, `Consumer` local).
- [ ] Toutes les chaînes affichées dans les deux ARB ; aucune couleur en dur (utiliser `Theme.of(context).colorScheme`).
- [ ] `SafeArea` sur les pages ; affichage vérifié en clair et en sombre, sur téléphone et tablette.
- [ ] Tests listés dans la fiche écrits et verts ; `/check` vert.
- [ ] Aucune clé ni secret dans `lib/`.

### Outils
- Après modification freezed / json / Drift / ARB : `/gen`.
- Vérification complète : `/check` (ou `powershell -ExecutionPolicy Bypass -File .claude/scripts/check.ps1`).
- Audit avant PR : agent `spotshare-reviewer`.
