# F04 — Base locale Drift

> **Enablers** : F00 · **Débloque** : F13 (puis F34) · **Branche** : `feature/f04-local-database`
> **Skills à lire** : `offline-sync` (§Schéma Drift), `testing` (§Drift en mémoire), `gen`

## 1. Objectif & exigences du sujet
Créer la base SQLite locale (Drift) qui sert de **source de vérité de l'UI** pour les spots et qui contient l'outbox des écritures différées.
Exigences couvertes : base de données locale et stratégie de synchronisation (§2.6), persistance hors ligne des spots (grille §4).

## 2. Contrats fournis
| Élément | Fichier |
|---|---|
| `SpotsTable` (`@DataClassName('SpotRow')`, `tableName => 'spots'`) | `lib/core/database/tables/spots_table.dart` |
| `PendingOpsTable` (`@DataClassName('PendingOpRow')`, `tableName => 'pending_ops'`) | `lib/core/database/tables/pending_ops_table.dart` |
| `PendingOpType` enum : `createSpot`, `updateSpot`, `toggleLike`, `addComment`, `rateSpot` | `lib/core/database/tables/pending_ops_table.dart` |
| `StringListConverter` (List<String> ↔ JSON) | `lib/core/database/converters.dart` |
| `SpotDao` | `lib/core/database/daos/spot_dao.dart` |
| `OutboxDao` | `lib/core/database/daos/outbox_dao.dart` |
| `AppDatabase` (`schemaVersion 1`, `driftDatabase(name: 'spotshare')`, constructeur optionnel `QueryExecutor`) | `lib/core/database/app_database.dart` |
| `appDatabaseProvider` (`Provider<AppDatabase>`, `ref.onDispose(db.close)`, non autoDispose) | `lib/core/database/database_providers.dart` |

### Colonnes de `SpotsTable`
`id` (PK), `authorId`, `authorName`, `title`, `description`, `category`, `tags` (StringListConverter), `address`, `lat`, `lng`, `geohash`, `photoUrls` (StringListConverter), `localPhotoPaths` (StringListConverter, défaut `'[]'`), `thumbUrl` (nullable), `videoUrl` (nullable), `ratingAvg` (défaut 0), `ratingCount` (défaut 0), `likesCount` (défaut 0), `commentsCount` (défaut 0), `isPendingSync` (défaut false), `createdAt`, `updatedAt`, `cachedAt`.

### Colonnes de `PendingOpsTable`
`id` (PK, uuid de l'op), `type` (`textEnum<PendingOpType>()`), `entityId`, `payload` (JSON texte), `attempts` (défaut 0), `lastError` (nullable), `nextAttemptAt` (nullable), `createdAt`.

### Méthodes des DAO
```dart
// SpotDao
Stream<List<SpotRow>> watchLatest({required int limit, String? category});
Stream<SpotRow?> watchById(String id);
Stream<List<SpotRow>> watchByAuthor(String authorId);
Future<List<SpotRow>> getAll();
Future<void> upsertAll(List<SpotsTableCompanion> rows); // ne remplace JAMAIS une ligne isPendingSync = true
Future<void> upsert(SpotsTableCompanion row);           // écrit toujours (écriture locale de l'utilisateur)
Future<void> markSynced(String id, {required List<String> photoUrls, String? thumbUrl});
Future<int> deleteById(String id);
Future<int> purgeOlderThan(DateTime limit, {required Set<String> keepIds});

// OutboxDao
Future<void> enqueue(PendingOpsTableCompanion op);
Future<List<PendingOpRow>> nextBatch(DateTime now); // ops dont nextAttemptAt <= now, triées par createdAt
Stream<int> watchPendingCount();
Future<void> remove(String id);
Future<void> markFailed(String id, {required String error, required DateTime nextAttemptAt});
```

## 3. Fichiers à créer
```
lib/core/database/converters.dart
lib/core/database/tables/spots_table.dart
lib/core/database/tables/pending_ops_table.dart
lib/core/database/daos/spot_dao.dart
lib/core/database/daos/outbox_dao.dart
lib/core/database/app_database.dart
lib/core/database/database_providers.dart
test/core/database/spot_dao_test.dart
test/core/database/outbox_dao_test.dart
```
Puis `/gen` (génère `*.g.dart`).

## 4. Backend
Aucun.

## 5. Clés ARB
Aucune.

## 6. Étapes (1 commit chacune)
1. Tables, convertisseur, `AppDatabase`, provider, `/gen` → `feat(database): add drift database with spots and pending ops tables`
2. `SpotDao` + tests → `feat(database): add spot dao`
3. `OutboxDao` + tests → `feat(database): add outbox dao`

## 7. Critères d'acceptation
- [ ] `upsertAll` ignore les lignes locales `isPendingSync = true` (implémentation : filtrer les ids pending avant `insertAllOnConflictUpdate`).
- [ ] Une `MigrationStrategy` est déclarée (vide pour la v1, commentée).
- [ ] Les tests utilisent `AppDatabase(NativeDatabase.memory())`.

## 8. Tests attendus
- `spot_dao_test.dart` : `'watchLatest returns spots ordered by createdAt desc'`, `'watchLatest filters by category'`, `'upsertAll does not overwrite a pending local spot'`, `'purgeOlderThan keeps listed ids'`.
- `outbox_dao_test.dart` : `'nextBatch returns ops in creation order'`, `'nextBatch skips ops scheduled in the future'`, `'watchPendingCount reflects enqueue and remove'`.

## 9. Questions de soutenance probables
- Pourquoi Drift est-il la source de vérité de l'UI alors que Firestore a déjà un cache ?
- Que se passe-t-il au prochain changement de schéma ? (`schemaVersion` + migration)
- Pourquoi l'id d'une op et l'id d'un spot sont-ils des uuid générés côté client ?
