---
name: new-feature
description: Génère le squelette d'une nouvelle feature SpotShare en Clean Architecture (domain/data/presentation + providers + tests miroir) à partir des templates du skill architecture. À utiliser via /new-feature <nom> [description] quand on démarre une fonctionnalité.
disable-model-invocation: true
argument-hint: "<nom_feature_snake_case> [description courte]"
---

# /new-feature

Arguments : `$ARGUMENTS`. Le premier mot est le nom de la feature en `snake_case` (ex. `comments`), le reste sert de description.

## Étapes
1. **Lire** `.claude/skills/architecture/SKILL.md` et les templates `templates/feature/*.dart.tmpl`.
2. **Clarifier en 3 lignes** (sans poser de question si c'est évident) : entités, opérations (lecture stream / écritures), sources (Firestore, Drift, Function), écrans.
3. **Créer** (en remplaçant `Spot`/`spot` par l'entité) :
   ```
   lib/features/<f>/domain/entities/<entity>.dart
   lib/features/<f>/domain/repositories/<f>_repository.dart
   lib/features/<f>/domain/usecases/<verb>_<entity>.dart        (une par écriture)
   lib/features/<f>/data/dtos/<entity>_dto.dart
   lib/features/<f>/data/mappers/<entity>_mapper.dart
   lib/features/<f>/data/datasources/<f>_remote_data_source.dart
   lib/features/<f>/data/datasources/<f>_local_data_source.dart  (si cache/offline)
   lib/features/<f>/data/repositories/<f>_repository_impl.dart
   lib/features/<f>/presentation/<f>_providers.dart
   lib/features/<f>/presentation/controllers/<x>_controller.dart
   lib/features/<f>/presentation/pages/<x>_page.dart
   lib/features/<f>/presentation/widgets/
   test/features/<f>/domain/usecases/<verb>_<entity>_test.dart
   test/features/<f>/data/repositories/<f>_repository_impl_test.dart
   test/features/<f>/presentation/controllers/<x>_controller_test.dart
   test/features/<f>/presentation/pages/<x>_page_test.dart
   ```
4. **Brancher** : route dans `core/router/routes.dart` + `app_router.dart` ; clés l10n dans **les deux** ARB ; table Drift si besoin (+ `schemaVersion`) ; rules Firestore si nouvelle collection.
5. **Générer** : `/gen`.
6. **Vérifier** : `/check lib/features/<f>`.
7. **Résumer** : fichiers créés, TODO restants, et proposer la branche `feature/<f>-<desc>` et le premier commit `feat(<f>): scaffold <f> feature`.

## Règles
- Le code produit doit compiler et ses tests doivent passer (même minimalistes). Pas de fichier vide.
- Respecter toutes les règles d'or du `CLAUDE.md` (domain pur, `build` ≤ 80, `const`, l10n, `AsyncValue`).
- Ne pas créer d'abstraction non utilisée (pas de datasource locale si la feature n'est pas offline).
