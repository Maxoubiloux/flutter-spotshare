---
name: readme-deliverable
description: Rédige ou met à jour le README.md livrable de SpotShare avec toutes les sections exigées (présentation, captures clair/sombre, diagramme d'architecture, modèle de données, répartition des tâches, installation/build, variables d'environnement, choix techniques et packages). À utiliser via /readme-deliverable, notamment avant le rendu.
disable-model-invocation: true
argument-hint: "[section à mettre à jour]"
---

# /readme-deliverable

Le README est **évalué**. Il est rédigé en français, de façon professionnelle et concise. Il est mis à jour à partir de l'état réel du code : ne rien inventer. Une fonctionnalité absente est marquée « 🚧 en cours » ou retirée.

## Sections obligatoires (dans cet ordre)
1. **Titre + pitch** (2-3 lignes) + badges (Flutter, Dart, Firebase, licence).
2. **Fonctionnalités** : les 6 axes avec ✅ / 🚧, en courtes puces.
3. **Captures d'écran** : tableau à 2 colonnes **Clair | Sombre** pour feed, fiche, création + annotation, carte, profil, tablette. Images dans `docs/screenshots/` (PNG ≤ 400 Ko, largeur 360 px dans le tableau via `<img width="360">`).
   Pour les produire : `flutter screenshot -d <device> -o docs/screenshots/feed_light.png`, ou les captures de l'appareil.
4. **Architecture** : diagramme Mermaid des couches et du flux de données (UI → Notifier → UseCase → Repository → Drift/Firestore/Functions), plus un paragraphe sur Riverpod et l'offline-first.
   ```mermaid
   flowchart LR
     UI[Widgets] --> C[Notifiers Riverpod] --> UC[Use cases] --> R{{Repository}}
     R --> L[(Drift)] & F[(Firestore)] & S[(Storage)] & CF[[Cloud Functions]]
     SY[SyncService] --> L & F
   ```
5. **Modèle de données** : diagramme de classes Mermaid (reprendre `.claude/skills/firebase-backend/references/data-model.md` en l'alignant sur les entités réelles de `lib/features/*/domain/entities`), plus l'arborescence des collections Firestore.
6. **Répartition des tâches** : tableau Membre | Axes / features | Principales contributions | Nb commits. Générer les chiffres avec :
   ```bash
   git shortlog -sne --no-merges
   git log --author="<nom>" --no-merges --pretty=format:"%s" | sed -E 's/^([a-z]+)\(([^)]+)\).*/\2/' | sort | uniq -c | sort -rn
   ```
   Les noms des membres sont **à demander à l'utilisateur** s'ils ne sont pas dans le dépôt.
7. **Installation & build pas à pas** : prérequis (versions de Flutter, Node, Firebase CLI, JDK, Xcode), clone, `flutter pub get`, `/gen`, configuration Firebase (`flutterfire configure`), émulateurs, `flutter run`, builds release (renvoyer vers les commandes de `build-release`).
8. **Variables d'environnement & secrets** : tableau Variable | Où | Exemple | Obligatoire, couvrant `env/dev.json`, `android/local.properties` (`MAPS_API_KEY`), `ios/Flutter/Secrets.xcconfig`, le secret de Function `MAPS_API_KEY`, `functions/.secret.local`. Expliquer **pourquoi** les clés Geocoding/Places sont côté serveur.
9. **Choix techniques** : tableau Besoin | Package | Justification | Alternative écartée (Riverpod vs BLoC, Drift vs Hive, google_maps vs flutter_map, go_router, freezed...). Récupérer les versions réelles dans `pubspec.lock`.
10. **Qualité** : commandes de tests, couverture actuelle (chiffre réel), lints, règle des 80 lignes, CI éventuelle.
11. **Sécurité** : résumé des règles Firestore/Storage, App Check.
12. **Licence**.

## Procédure
1. Lire `pubspec.yaml`/`pubspec.lock`, l'arborescence `lib/`, `firestore.rules`, `functions/src`, `git log`.
2. Vérifier quelles captures existent dans `docs/screenshots/` et lister celles qui manquent.
3. Écrire ou mettre à jour seulement la section demandée (`$ARGUMENTS`), ou tout le fichier si rien n'est précisé.
4. Valider le rendu des blocs Mermaid (syntaxe) et des liens relatifs.
5. Proposer le commit `docs(readme): ...`.
