---
name: commit
description: Prépare des commits atomiques au format Conventional Commits pour SpotShare, gère les branches feature et la création de Pull Request. À utiliser via /commit quand des changements sont prêts, ou pour découper un gros diff en commits propres.
disable-model-invocation: true
argument-hint: "[message ou indication] [--pr]"
---

# /commit

## Format (Conventional Commits 1.0)
```
<type>(<scope>): <description impérative en anglais, minuscule, sans point, ≤ 72 car.>

[corps optionnel : le POURQUOI, pas le comment]

[footer : BREAKING CHANGE: ..., Refs #12]
```
| type | usage |
|---|---|
| `feat` | nouvelle fonctionnalité visible |
| `fix` | correction de bug |
| `refactor` | restructuration sans changement de comportement (ex. découpage d'un build > 80 lignes) |
| `perf` | optimisation (rebuilds, cache image) |
| `test` | ajout ou correction de tests uniquement |
| `docs` | README, commentaires, skills |
| `style` | formatage pur |
| `build` | pubspec, gradle, Podfile, dépendances |
| `ci` | pipelines |
| `chore` | maintenance, config, `.claude/` |

**Scopes** = features ou zones : `auth`, `profile`, `feed`, `spot-detail`, `spot-editor`, `map`, `social`, `sync`, `settings`, `core`, `theme`, `l10n`, `db`, `rules`, `functions`, `deps`.

Exemples :
- `feat(feed): add vertical immersive page view with lazy pagination`
- `fix(sync): keep pending spots when remote refresh completes`
- `test(spot-editor): cover title validation and submit states`
- `refactor(spot-detail): extract gallery and header widgets`

## Procédure
1. `git status` et `git diff` (puis `git diff --staged`) pour comprendre **tous** les changements.
2. **Vérifier la branche** : si on est sur `main`, créer `git switch -c feature/<scope>-<desc-courte>` (ou `fix/...`). On ne committe jamais directement sur `main`.
3. **Contrôle rapide** avant de committer : `/check fast` (au minimum `dart format` + `flutter analyze` sur les fichiers touchés). Ne pas committer si l'analyse échoue, sauf demande explicite.
4. **Sécurité** : refuser de stager `env/*.json` (hors `.example`), `key.properties`, `*.jks`, `.secret.local`, `google-services.json` si le dépôt doit rester public et que l'équipe a choisi de ne pas le versionner. Rechercher `AIza` dans le diff : une clé Google ne doit pas apparaître hors des fichiers de config Firebase autorisés.
5. **Découper** en commits atomiques : un commit = un changement logique qui compile. Ajouter fichier par fichier (`git add <paths>`), jamais `git add -A` à l'aveugle. Le code et ses tests vont ensemble dans le même commit ; le code généré va avec sa source.
6. Rédiger le message (utiliser `$ARGUMENTS` comme indication s'il est fourni) et committer avec un HEREDOC.
7. Afficher `git log --oneline -n 5`.

## Pull Request (si `--pr` ou sur demande)
- `git push -u origin <branche>` : **demander l'accord** avant de pousser.
- `gh pr create --base main --title "<titre conventional>" --body` avec : résumé, captures (clair/sombre si UI), comment tester, checklist (`/check` OK, tests ajoutés, l10n FR/EN, pas de secret).
- Demander une revue à un autre membre de l'équipe : un historique équilibré entre les 3 membres est évalué.

## Hygiène de l'historique
- Pas de commits « wip », « fix », « update » ; faire un `git commit --amend` ou un squash **avant** le push uniquement.
- Merge des PR en *squash* ou *rebase* pour garder `main` lisible.
- Chaque membre committe sous sa propre identité (`git config user.name/email`) : vérifier avec `git shortlog -sn`.
