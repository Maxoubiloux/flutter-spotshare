---
name: check
description: Lance le contrôle qualité complet de SpotShare (pub get, codegen, l10n, format, analyze, règle build ≤ 80 lignes, tests + couverture, lint/build des Functions) et produit un rapport synthétique. À utiliser via /check avant chaque commit/PR, ou /check fast pendant le développement.
argument-hint: "[fast | <chemin de feature>]"
---

# /check

## Choix du mode selon `$ARGUMENTS`
- vide → **pipeline complet** ;
- `fast` → sans couverture ni Functions ;
- un chemin (ex. `lib/features/feed`) → ciblé : format, analyze et tests du dossier miroir uniquement.

## Pipeline complet
Si le script existe, l'utiliser (il gère les deux OS) :
- Windows : `powershell -ExecutionPolicy Bypass -File .claude/scripts/check.ps1`
- macOS/Linux/Git Bash : `bash .claude/scripts/check.sh`

Sinon, enchaîner à la main **en continuant même si une étape échoue** (pour tout remonter d'un coup) :
1. `flutter pub get`
2. `dart run build_runner build --delete-conflicting-outputs` (si `build_runner` est dans le pubspec)
3. `flutter gen-l10n` (si `l10n.yaml` existe)
4. `dart format --output=none --set-exit-if-changed lib test`
5. `flutter analyze --fatal-infos`
6. `dart run .claude/scripts/check_build_length.dart lib`
7. `flutter test --coverage`
8. si `functions/package.json` existe : `npm --prefix functions run lint` puis `npm --prefix functions run build`

## Mode ciblé (`<chemin>`)
```bash
dart format <chemin> test/<chemin sans lib/>
flutter analyze <chemin>
dart run .claude/scripts/check_build_length.dart <chemin>
flutter test test/<chemin sans lib/>
```

## Après exécution
1. Rapport court en tableau : étape, OK/FAIL, résumé de l'erreur.
2. Pour chaque échec, donner la cause et la correction proposée avec `fichier:ligne` :
   - **format** : lancer `dart format lib test` (correction mécanique, à appliquer directement) ;
   - **analyze** : corriger. Pour les `prefer_const_*`, `dart fix --apply` est sûr ;
   - **build() > 80** : proposer un découpage en `StatelessWidget` (noms + responsabilités) ;
   - **tests** : distinguer test cassé (bug) et test obsolète (comportement voulu changé) ; ne jamais affaiblir un test juste pour le faire passer.
3. Si la couverture est disponible, afficher le % des lignes de `lib/features/*/domain` et `data` à partir de `coverage/lcov.info` (somme LH / somme LF).
4. Ne jamais committer automatiquement.
