# F34 — Outbox et synchronisation différée

> **Enablers** : F14, F15, F16, F33 · **Débloque** : F41 · **Branche** : `feature/f34-offline-sync`
> **Skills à lire** : `offline-sync` (en entier), `riverpod-state` (§autoDispose et cycle de vie), `testing` (§Drift en mémoire)

## 1. Objectif & exigences du sujet
Rendre l'app utilisable sans réseau : créer un spot (avec photos) hors ligne, liker, commenter et noter hors ligne ; tout est enregistré localement, affiché immédiatement avec un badge « en attente », puis synchronisé automatiquement au retour du réseau. Pré-charger les images pour la consultation hors ligne.
Exigences couvertes : §2.6 en entier (cache de consultation **images comprises**, base locale, « capture hors-ligne & synchronisation différée automatique ») ; grille §4 « Persistance hors-ligne des spots ».

## 2. Contrats
**Consommés** : `AppDatabase`, `SpotDao`, `OutboxDao`, `PendingOpType` (F04) ; `SpotRepositoryImpl` (F13/F33) ; `LikeRepositoryImpl` (F14), `CommentRepositoryImpl` (F15), `RatingRepositoryImpl` (F16) ; `MediaRepository`, `PhotoUploadRepository` (F31) ; `ConnectivityService`, `isOnlineProvider`, `clockProvider`, `uuidProvider` (F01).

**Fournis** :
- `PendingOp` (entité freezed, `lib/features/sync/domain/entities/pending_op.dart`) : `id`, `type`, `entityId`, `Map<String, Object?> payload`, `attempts`, `lastError`, `createdAt`.
- `OutboxRepository` (domain) / `OutboxRepositoryImpl` (data, sur `OutboxDao`) : `enqueue(PendingOp)`, `next(DateTime now)`, `remove(id)`, `reschedule(id, error, attempts)`, `Stream<int> watchPendingCount()`.
- **Écriture locale d'abord** — modifier les repositories existants :
  - `SpotRepositoryImpl.create/update` : écrit la ligne Drift (`isPendingSync: true`, `localPhotoPaths` remplis) puis `enqueue(createSpot|updateSpot)` avec le `SpotDraft` en JSON ; renvoie tout de suite `Success(spot)`. Si en ligne, déclenche `SyncService.syncNow()`.
  - `LikeRepositoryImpl.setLiked`, `CommentRepositoryImpl.addComment`, `RatingRepositoryImpl.rate` : si hors ligne (ou erreur `NetworkFailure`), `enqueue(toggleLike|addComment|rateSpot)` et `Success` ; l'état optimiste des controllers reste affiché.
- `OpHandler` (interface data) + une implémentation par type : `CreateSpotHandler` (upload photos via F31 puis écriture Firestore avec le **même id**, puis `SpotDao.markSynced` et suppression des fichiers locaux), `UpdateSpotHandler`, `ToggleLikeHandler`, `AddCommentHandler`, `RateSpotHandler`. Toutes sont **idempotentes** (ids client, `set` plutôt que `add`).
- `SyncService` (`lib/features/sync/data/sync_service.dart`) :
  - démarré par `syncServiceProvider` (non autoDispose, lu dans `app.dart`) ; écoute `onlineChanges` (passage à `true`) et `AppLifecycleListener.onResume` ;
  - `syncNow()` : verrou `_isRunning` ; traite `next(now)` **dans l'ordre `createdAt`**, une op à la fois ;
  - succès → `remove` ; `NetworkFailure` → `attempts + 1`, `nextAttemptAt = now + min(2^attempts s, 5 min)`, arrêt du lot ; `PermissionFailure`/`ValidationFailure` → op marquée en échec définitif (`attempts = -1`) et signalée.
- `syncStatusProvider` : `StreamProvider<SyncStatus>` (`idle`, `syncing`, `pending(count)`, `failed(count)`).
- Widgets (`lib/features/sync/presentation/widgets/`) :
  - **`OfflineBanner`** (`ConsumerWidget`, `AnimatedSwitcher`) : bandeau « Hors ligne » / « Synchronisation… » ; placé dans `AppShell` (F03) **sans** reconstruire la page ;
  - **`PendingSyncBadge({required bool isPending})`** : petite pastille réutilisée sur `FeedCard`, `SpotHeader`, `SpotGridTile` ;
  - `SyncFailuresSheet` : liste des ops en échec avec « Réessayer » / « Abandonner ».
- **Cache de consultation** :
  - `ImagePrecacheService` : après chaque refresh du feed (F13), télécharge les `thumbUrl` et la première photo des N derniers spots via `DefaultCacheManager().downloadFile` ;
  - `CachePurgeService` : au démarrage, `SpotDao.purgeOlderThan(now - 30 j, keepIds: favoris + pending)`.

## 3. Fichiers à créer
```
lib/features/sync/domain/entities/{pending_op,sync_status}.dart
lib/features/sync/domain/repositories/outbox_repository.dart
lib/features/sync/data/repositories/outbox_repository_impl.dart
lib/features/sync/data/handlers/{op_handler,create_spot_handler,update_spot_handler,toggle_like_handler,add_comment_handler,rate_spot_handler}.dart
lib/features/sync/data/sync_service.dart
lib/features/sync/data/{image_precache_service,cache_purge_service}.dart
lib/features/sync/presentation/sync_providers.dart
lib/features/sync/presentation/widgets/{offline_banner,pending_sync_badge,sync_failures_sheet}.dart
(modifier) lib/features/spot/data/repositories/spot_repository_impl.dart
(modifier) lib/features/social/data/repositories/{like,comment,rating}_repository_impl.dart
(modifier) lib/core/router/app_shell.dart, widgets feed / fiche / grille (badge)
test/features/sync/data/sync_service_test.dart
test/features/sync/data/handlers/create_spot_handler_test.dart
test/features/sync/data/repositories/outbox_repository_impl_test.dart
test/features/spot/data/repositories/spot_repository_impl_offline_test.dart
test/features/sync/presentation/widgets/offline_banner_test.dart
```

## 4. Backend
Aucun nouveau : les handlers réutilisent les écritures Firestore / Storage existantes, déjà couvertes par les règles.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `syncOffline` | Hors ligne — vos actions seront envoyées plus tard | Offline — your actions will be sent later |
| `syncInProgress` | Synchronisation… | Syncing… |
| `syncPending` | `{count, plural, =1{1 action en attente} other{{count} actions en attente}}` | `{count, plural, =1{1 pending action} other{{count} pending actions}}` |
| `syncFailed` | Certaines actions n'ont pas pu être envoyées | Some actions could not be sent |
| `syncRetry` | Réessayer | Retry |
| `syncDiscard` | Abandonner | Discard |
| `syncDone` | Tout est synchronisé | Everything is synced |

## 6. Étapes (1 commit chacune)
1. `PendingOp`, `OutboxRepository` + impl + tests → `feat(sync): add outbox repository`
2. Création / édition de spot locale d'abord + tests → `feat(spot): save spots locally first and queue them for sync`
3. Likes, commentaires, notes mis en file hors ligne + tests → `feat(social): queue likes, comments and ratings when offline`
4. Handlers idempotents + tests → `feat(sync): add idempotent operation handlers`
5. `SyncService` (déclencheurs, ordre, verrou, backoff) + tests → `feat(sync): sync pending operations when network returns`
6. `OfflineBanner`, `PendingSyncBadge`, `SyncFailuresSheet` → `feat(sync): show offline and pending sync state`
7. Pré-chargement des images et purge du cache → `feat(sync): precache images and purge stale cache`

## 7. Critères d'acceptation
- [ ] **Scénario de démo** : mode avion → créer un spot avec photo annotée → badge « en attente » visible dans le feed et « Mes spots » → réseau rétabli → synchronisation automatique sans action → spot visible sur un second appareil.
- [ ] Rejouer deux fois la même op ne crée aucun doublon (même id).
- [ ] Les photos hors ligne s'affichent depuis le fichier local tant que l'URL n'existe pas.
- [ ] Le bandeau hors ligne n'entraîne pas de rebuild de la page (DevTools).
- [ ] Images du feed consultables en mode avion après un premier chargement en ligne.

## 8. Tests attendus
- `outbox_repository_impl_test.dart` : `'next returns ops by creation order'`, `'reschedule applies exponential backoff capped at 5 minutes'`.
- `spot_repository_impl_offline_test.dart` : `'create offline stores pending row and enqueues op'`, `'remote refresh does not overwrite pending row'`.
- `create_spot_handler_test.dart` : `'uploads photos then writes spot with same id'`, `'running twice does not duplicate the spot'`.
- `sync_service_test.dart` (`StreamController<bool>` pour la connectivité, `fakeAsync`) : `'runs when network comes back'`, `'processes ops in order and stops on network failure'`, `'does not run twice concurrently'`, `'marks permission errors as failed'`.
- `offline_banner_test.dart` : `'shows offline message when offline'`, `'hides when online and nothing pending'`.

## 9. Questions de soutenance probables
- Expliquez le principe « Drift source de vérité + outbox ».
- Comment garantissez-vous l'idempotence lors d'un rejeu ?
- Quelle stratégie de conflit appliquez-vous (last-write-wins, lignes pending protégées) ?
