---
name: gen
description: Régénère le code généré de SpotShare (freezed, json_serializable, drift via build_runner, et localisations via gen-l10n). À utiliser via /gen après toute modification d'entité freezed, DTO, table Drift ou fichier ARB, ou quand l'analyzer signale des fichiers .g.dart/.freezed.dart manquants.
argument-hint: "[watch | clean]"
---

# /gen

Selon `$ARGUMENTS` :
- vide :
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  flutter gen-l10n
  ```
- `watch` (à lancer en arrière-plan pendant le développement) :
  ```bash
  dart run build_runner watch --delete-conflicting-outputs
  ```
- `clean` (en cas d'erreurs de cache incompréhensibles) :
  ```bash
  dart run build_runner clean
  flutter clean && flutter pub get
  dart run build_runner build --delete-conflicting-outputs
  flutter gen-l10n
  ```

## Diagnostic des erreurs fréquentes
- `part 'x.g.dart'` manquant ou mal nommé → le nom doit être exactement celui du fichier.
- freezed 3 : les classes doivent être déclarées `abstract class X with _$X` (ou `sealed class` pour les unions).
- Drift : une table ajoutée doit figurer dans `@DriftDatabase(tables: [...])`. Après un changement de schéma, incrémenter `schemaVersion` et écrire la migration.
- ARB : une clé présente dans `app_fr.arb` mais absente de `app_en.arb` produit un warning « untranslated ». Corriger dans les deux fichiers.
- Conflit de versions analyzer/build_runner → `flutter pub upgrade --major-versions` sur les dev deps concernées, puis relancer.

Ensuite : `flutter analyze` pour confirmer qu'il ne reste aucune erreur.
Les fichiers générés **sont committés** (pour que le dépôt compile directement à la correction) : `*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`.
