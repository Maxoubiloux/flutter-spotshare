# F41 — Build release et README livrable

> **Enablers** : tous les autres tickets · **Débloque** : rendu final · **Branche** : `feature/f41-release-readme`
> **Skills à lire** : `build-release`, `readme-deliverable`, `defense-prep`, `ui-guidelines` (§7 profilage), `firebase-backend` (§Checklist sécurité)

## 1. Objectif & exigences du sujet
Produire les binaires de démonstration Android et iOS, vérifier la performance sur appareil physique et rédiger le README exigé par les consignes.
Exigences couvertes : livrables « Dépôt Git… avec toutes ses dépendances », « README.md professionnel » (présentation, captures clair/sombre, diagramme d'architecture, modèle de données, tableau de répartition, installation et build pas à pas, variables d'environnement, choix techniques et packages) ; démonstration live sur terminal physique ; §3.4 fluidité 60/120 fps.

## 2. Contrats
**Consommés** : l'application complète ; `data-model.md` (diagramme de classes Mermaid) ; `docs/features/README.md` (graphe des tickets).

**Fournis** :
- `android/key.properties.example` et configuration de signature release lue depuis `key.properties` (gitignoré), keystore hors dépôt.
- APK / AAB release : `flutter build apk --release --dart-define-from-file=env/prod.json` ; build iOS (`flutter build ipa` ou installation via Xcode sur appareil).
- Empreintes SHA-1/SHA-256 **release** ajoutées dans Firebase (Google Sign-In) et dans la restriction de la clé Maps.
- `README.md` (français) suivant le plan du skill `readme-deliverable` :
  1. Présentation + captures (`docs/screenshots/`, chaque écran clé en **clair et sombre**, téléphone + tablette) ;
  2. Fonctionnalités par axe du sujet ;
  3. Architecture : diagramme Mermaid des couches + arborescence + flux offline ;
  4. Modèle de données : diagramme de classes (repris de `data-model.md`) + collections Firestore ;
  5. **Tableau de répartition des tâches par membre** (tickets réalisés, PR, nombre de commits — `git shortlog -sn`) ;
  6. Installation et build pas à pas (Flutter, Firebase CLI, FlutterFire, émulateurs, `env/dev.json`, `local.properties`, `Secrets.xcconfig`, secret `MAPS_API_KEY`) ;
  7. Variables d'environnement (tableau clé / rôle / où la définir / exemple) ;
  8. Choix techniques et packages tiers (tableau package / rôle / pourquoi) ;
  9. Tests et qualité (commandes, couverture, tests de règles) ;
  10. Performance : captures DevTools (mode profile, appareil physique).
- `docs/demo-script.md` : déroulé de la démo de 3 minutes (connexion → feed et like → fiche Hero + galerie → carte clustering → création hors ligne avec photo annotée → retour réseau et synchro → partage par deep link) et plan B (vidéo enregistrée, données de seed).

## 3. Fichiers à créer
```
android/key.properties.example
android/app/build.gradle.kts            (signingConfigs release)
README.md                               (réécriture complète)
docs/screenshots/*.png
docs/architecture.md                    (si le README devient trop long)
docs/demo-script.md
```

## 4. Backend
- Vérifier que le projet Firebase de production a : règles déployées, index déployés, Functions déployées, secret `MAPS_API_KEY` défini, App Check en mode application. **Chaque déploiement nécessite l'accord explicite de l'équipe.**

## 5. Clés ARB
Aucune nouvelle. Vérifier qu'aucune clé n'existe dans un seul des deux fichiers (script ou `flutter gen-l10n` sans avertissement `untranslated`).

## 6. Étapes (1 commit chacune)
1. Signature release Android + empreintes release → `build(android): configure release signing`
2. Build release Android et iOS testés sur appareil physique → `build: verify release builds on physical devices`
3. Profilage DevTools (feed, carte, annotation) + corrections de jank éventuelles → `perf: fix jank found while profiling`
4. Captures clair / sombre / tablette → `docs: add screenshots`
5. README complet → `docs: write deliverable readme`
6. Script de démo → `docs: add demo script`

## 7. Critères d'acceptation
- [ ] `/check` entièrement vert sur `main` (format, analyze, build ≤ 80 lignes, tests, Functions, règles).
- [ ] APK release installé et testé sur un téléphone Android physique ; app testée sur un iPhone physique.
- [ ] Aucun secret dans le dépôt (`git log -p | grep -i "AIza"` vide hors clé Maps restreinte documentée, `env/*.json` absents).
- [ ] README conforme à toutes les rubriques des consignes, captures clair **et** sombre présentes.
- [ ] Tableau de répartition cohérent avec l'historique Git.

## 8. Tests attendus
Pas de nouveau test ; exécution complète de `flutter test --coverage` (objectif ≥ 70 % sur `domain/` et `data/`) et des tests de règles.

## 9. Questions de soutenance probables
- Comment un nouveau développeur lance-t-il le projet de zéro ?
- Où sont stockées les clés et comment sont-elles protégées ?
- Montrez une capture DevTools prouvant l'absence de jank.
