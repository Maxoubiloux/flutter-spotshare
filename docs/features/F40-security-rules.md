# F40 — Règles de sécurité complètes et tests de règles

> **Enablers** : F11, F14, F15, F16, F33 · **Débloque** : F41 · **Branche** : `feature/f40-security-rules`
> **Skills à lire** : `firebase-backend` (§Règles de sécurité, §Checklist sécurité, + `firestore-rules.md`), `testing` (§Règles Firestore), `firebase-emulators`

## 1. Objectif & exigences du sujet
Consolider les blocs de règles ajoutés par chaque ticket, vérifier qu'aucun accès n'est trop ouvert, et **prouver** le comportement par des tests automatisés sur l'émulateur. Finaliser App Check et la checklist sécurité.
Exigences couvertes : §4.2 « Restriction des accès en lecture/écriture en fonction du rôle et de l'état d'authentification » ; grille §3 « définition de règles de sécurité strictes » ; grille §5 robustesse.

## 2. Contrats
**Consommés** : `firestore.rules`, `storage.rules`, `firestore.indexes.json`, Functions (F14, F15, F16, F33, F30).

**Fournis** :
- `firestore.rules` final, aligné sur `references/firestore-rules.md` + ajouts des tickets (`videoUrl`, champs `userName`/`userAvatar` des notes, `comment` ≤ 500) ; deny-all final `match /{document=**}`.
- `storage.rules` final (spots < 5 Mo, avatars < 2 Mo, images uniquement, deny-all).
- Dossier **`rules-test/`** (Node, `@firebase/rules-unit-testing` + vitest), `package.json` avec `npm test`, projet `demo-spotshare`.
- Script : `firebase emulators:exec --only firestore,storage "npm --prefix rules-test test"`, ajouté à `.claude/scripts/check.ps1` et `check.sh` (étape facultative si l'émulateur est absent).

## 3. Fichiers à créer
```
rules-test/package.json
rules-test/tsconfig.json
rules-test/vitest.config.ts
rules-test/fixtures.ts                  (validSpot, validComment, validRating, validUser)
rules-test/users.rules.test.ts
rules-test/spots.rules.test.ts
rules-test/social.rules.test.ts         (likes, favorites, comments, ratings)
rules-test/storage.rules.test.ts
firestore.rules                         (consolidation)
storage.rules                           (consolidation)
```

## 4. Backend — cas à couvrir
| Collection | Doit réussir | Doit échouer |
|---|---|---|
| `users/{uid}` | lecture connectée ; création/maj par soi avec champs valides | lecture anonyme ; écriture du profil d'un autre ; écrire `spotsCount` ; bio > 280 |
| `users/{uid}/favorites` | lecture/écriture par soi | accès par un autre utilisateur |
| `spots/{id}` | création par l'auteur avec compteurs à 0 ; maj du titre par l'auteur ; suppression par l'auteur | `authorId` usurpé ; compteurs ≠ 0 à la création ; maj de `likesCount`/`ratingAvg` ; maj par un autre ; titre < 3 ; 7 photos ; catégorie inconnue ; champ inconnu |
| `spots/{id}/likes/{uid}` | create/delete par soi | like pour un autre uid ; update |
| `spots/{id}/comments/{cid}` | création par l'auteur (1–500) ; suppression par l'auteur | texte vide ou > 500 ; update ; suppression par un autre |
| `spots/{id}/ratings/{uid}` | note 1–5 par soi ; modification | note 0 ou 6 ; note pour un autre uid ; valeur non entière |
| Storage `spots/{uid}/...` | image < 5 Mo par le propriétaire | fichier non image ; > 5 Mo ; écriture dans le dossier d'un autre |
| Storage `avatars/{uid}/...` | image < 2 Mo par soi | autre utilisateur |

Checklist (skill `firebase-backend`) à cocher dans la PR : aucune règle `if true` ni règle temporelle de test ; App Check activé (Play Integrity / DeviceCheck en release, provider debug en dev) ; clé Maps SDK restreinte ; clés Geocoding uniquement en secret de Function ; fichiers sensibles dans `.gitignore`.

## 5. Clés ARB
Aucune.

## 6. Étapes (1 commit chacune)
1. Projet `rules-test/` + fixtures → `test(rules): set up firestore rules test project`
2. Tests `users` et `favorites` (+ corrections de règles éventuelles) → `test(rules): cover users rules`
3. Tests `spots` → `test(rules): cover spots rules`
4. Tests `likes`, `comments`, `ratings` → `test(rules): cover social rules`
5. Tests Storage → `test(rules): cover storage rules`
6. Consolidation finale, intégration au script `/check`, checklist sécurité → `chore(firebase): finalize security rules and app check`

## 7. Critères d'acceptation
- [ ] Tous les cas du tableau sont couverts par au moins un test et passent.
- [ ] Chaque échec attendu utilise `assertFails`, chaque succès `assertSucceeds`.
- [ ] Le déploiement des règles (`firebase deploy --only firestore:rules,storage`) n'est fait qu'après accord explicite de l'équipe.

## 8. Tests attendus
Un `it(...)` par ligne du tableau §4, nommé en phrase de comportement (ex. `'rejects a spot whose authorId is another user'`, `'rejects a client update of likesCount'`).

## 9. Questions de soutenance probables
- Comment empêchez-vous un utilisateur de gonfler le nombre de likes ?
- Que vérifie `keys().hasOnly` et pourquoi est-ce important ?
- Montrez un test de règle qui échoue volontairement.
