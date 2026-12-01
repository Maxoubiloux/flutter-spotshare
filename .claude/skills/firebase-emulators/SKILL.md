---
name: firebase-emulators
description: Pilote la suite d'émulateurs Firebase de SpotShare (démarrage avec import/export, seed de données, tests des rules et Functions) et encadre les déploiements (rules, index, storage, functions, secrets) qui exigent une confirmation explicite. À utiliser via /firebase-emulators [start|seed|test-rules|deploy].
disable-model-invocation: true
argument-hint: "[start | seed | test-rules | deploy <cible>]"
---

# /firebase-emulators

## `start` (défaut)
```bash
npm --prefix functions run build
firebase emulators:start --import ./emulator-data --export-on-exit
```
Lancer en **arrière-plan** (processus long). L'UI est sur http://localhost:4000. Côté app :
`flutter run --dart-define-from-file=env/dev.json`, avec `USE_EMULATORS=true`.
Appareil physique : `"host": "0.0.0.0"` dans `firebase.json` et l'IP LAN du PC dans `env/dev.json` (`EMULATOR_HOST`).

## `seed`
Script `tool/seed/seed.ts` (ou `functions/src/seed.ts`), avec firebase-admin pointé sur les émulateurs :
```bash
FIRESTORE_EMULATOR_HOST=localhost:8080 FIREBASE_AUTH_EMULATOR_HOST=localhost:9099 \
  npx tsx tool/seed/seed.ts
```
Il crée 3 utilisateurs de démo (un par membre), une trentaine de spots répartis sur 3 villes et toutes les catégories, des notes, des likes et des commentaires. Les **mots de passe de démo** sont dans `tool/seed/README.md` et réservés aux émulateurs.
Sous PowerShell : `$env:FIRESTORE_EMULATOR_HOST='localhost:8080'; npx tsx tool/seed/seed.ts`.

## `test-rules`
```bash
firebase emulators:exec --only firestore,storage "npm --prefix functions test"
```
Voir le skill `testing` (section « Règles Firestore »). Tout changement de `firestore.rules` doit être accompagné d'un test qui prouve à la fois l'autorisation et le refus.

## `deploy <cible>` : TOUJOURS demander confirmation
Avant toute commande de déploiement, afficher : le projet ciblé (`firebase use`), la cible exacte et le diff des rules si pertinent. Attendre un **oui explicite**.
```bash
firebase use                                                  # vérifier le projet actif
firebase deploy --only firestore:rules,firestore:indexes      # rules + index
firebase deploy --only storage                                # storage rules
firebase deploy --only functions                              # toutes les functions
firebase deploy --only functions:geocode                      # une seule
```
Secrets : `firebase functions:secrets:set MAPS_API_KEY`. La valeur est saisie par l'utilisateur dans son terminal : ne jamais la demander dans le chat ni l'écrire dans un fichier versionné.

## Dépannage
- Port occupé → `npx kill-port 8080 9099 5001 9199 4000` ou changer les ports dans `firebase.json`.
- Java requis pour l'émulateur Firestore (JDK 11+).
- Functions non rechargées → relancer `npm --prefix functions run build` (ou `build:watch`).
- `10.0.2.2` pour l'émulateur Android, `localhost` pour le simulateur iOS, IP LAN pour un appareil réel.
