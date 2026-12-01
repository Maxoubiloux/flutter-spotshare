---
name: offline-sync
description: Mode hors ligne de SpotShare — base locale Drift comme source de vérité, cache images, outbox des écritures (spots, likes, commentaires, photos capturées offline), SyncService déclenché au retour du réseau, résolution de conflits. À utiliser pour tout ce qui touche à Drift, la connectivité, la synchronisation ou le comportement sans réseau.
---

# Offline-first avec Drift

## Principe (single source of truth)
```
Firestore ──(refresh si en ligne)──► Drift ──(Stream)──► Repository ──► UI
UI ──► use case ──► Repository ──► Drift (écrit immédiatement) + outbox
                                         │
            SyncService (réseau revenu) ◄┘──► Firestore / Storage ──► marque synchronisé
```
- L'UI **lit toujours Drift**. Le comportement est donc identique en ligne et hors ligne, et le jank est nul.
- Toute écriture est **locale d'abord**, puis placée dans l'outbox. L'utilisateur voit immédiatement son action, avec un badge « en attente » (`isPendingSync`).

## Packages
`drift`, `drift_flutter` (ouvre la base native multi-plateforme), dev : `drift_dev`, `build_runner`. Plus `path_provider`, `connectivity_plus`, `uuid`, `cached_network_image` (+ `flutter_cache_manager`).

## Schéma Drift (lib/core/database/)
```dart
@DataClassName('SpotRow')
class SpotsTable extends Table {
  @override String get tableName => 'spots';
  TextColumn get id => text()();
  TextColumn get authorId => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  TextColumn get address => text()();
  TextColumn get photoUrls => text().map(const StringListConverter())();  // JSON
  TextColumn get localPhotoPaths => text().map(const StringListConverter()).withDefault(const Constant('[]'))();
  RealColumn get ratingAvg => real().withDefault(const Constant(0))();
  IntColumn get likesCount => integer().withDefault(const Constant(0))();
  BoolColumn get isPendingSync => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get cachedAt => dateTime()();
  @override Set<Column> get primaryKey => {id};
}

@DataClassName('PendingOpRow')
class PendingOpsTable extends Table {
  @override String get tableName => 'pending_ops';
  TextColumn get id => text()();                      // uuid de l'opération
  TextColumn get type => textEnum<PendingOpType>()(); // createSpot, toggleLike, addComment, rate, uploadPhoto
  TextColumn get entityId => text()();
  TextColumn get payload => text()();                 // JSON
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  @override Set<Column> get primaryKey => {id};
}
// + FavoritesTable, CommentsTable (cache), UserProfileTable

@DriftDatabase(tables: [SpotsTable, PendingOpsTable, ...], daos: [SpotDao, OutboxDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'spotshare'));
  @override int get schemaVersion => 1;
  @override MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async { /* m.addColumn(...) par version */ },
  );
}
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
```
Après chaque modification de table : `/gen`, puis incrémenter `schemaVersion` et écrire la migration.

## Photos capturées hors ligne
1. `image_picker` (ou l'éditeur d'annotation) produit un fichier temporaire.
2. Le **copier** dans `getApplicationDocumentsDirectory()/pending_photos/<spotId>/<n>.jpg` : le dossier temporaire peut être purgé par l'OS.
3. Stocker le chemin dans `localPhotoPaths`. L'UI affiche `Image.file` tant que `photoUrls` est vide.
4. Op `uploadPhoto` dans l'outbox ; après l'upload Storage → `photoUrls` mis à jour → fichier local supprimé.

## Connectivité
`connectivity_plus` indique le *type* de réseau, pas l'accès réel. On le combine avec un ping léger (résolution DNS ou requête HEAD avec timeout de 3 s) :
```dart
class ConnectivityService {
  Stream<bool> get onlineChanges => Connectivity().onConnectivityChanged
      .asyncMap((_) => isOnline).distinct();
  Future<bool> get isOnline async { /* lookup('firestore.googleapis.com') avec timeout */ }
}
final isOnlineProvider = StreamProvider<bool>((ref) => ref.watch(connectivityServiceProvider).onlineChanges);
```
Un widget `OfflineBanner` (`ConsumerWidget`, `AnimatedSwitcher`) affiche l'état sans rebuild de la page.

## SyncService
- Démarré au lancement (provider non autoDispose) ; il écoute `onlineChanges` et se déclenche aussi au resume de l'app (`AppLifecycleListener`).
- Traite l'outbox **dans l'ordre `createdAt`**, une op à la fois, avec un verrou (`_isRunning`) pour éviter les doubles exécutions.
- Pour chaque op : exécute la commande Firestore/Storage → succès : supprime l'op et met `isPendingSync=false` → échec réseau : `attempts++`, backoff exponentiel (2^n s, max 5 min) → erreur permanente (`permission-denied`, `invalid-argument`) : marque l'op en échec et la signale à l'utilisateur.
- **Idempotence** : l'id du spot et l'id du commentaire sont générés côté client. Un rejeu fait `set()` sur le même doc, ce qui évite les doublons. Like = doc `likes/{uid}` (create/delete), donc naturellement idempotent.
- Dépendances d'ops : `uploadPhoto` avant `createSpot` ; `createSpot` n'est envoyé qu'une fois les URLs connues.

## Conflits
Last-write-wins basé sur `updatedAt` serveur. Au refresh, une ligne locale `isPendingSync=true` n'est **jamais écrasée** par la version distante. Les compteurs viennent toujours du serveur ; seul l'état « liké par moi » est local.

## Cache de consultation
- Au refresh du feed : upsert des N derniers spots et **pré-chargement** des miniatures (`precacheImage(CachedNetworkImageProvider(url), context)` ou `DefaultCacheManager().downloadFile`).
- Purge des spots non consultés depuis plus de 30 jours (`cachedAt`), hors favoris et hors pending.

## Tests
- Drift : `AppDatabase(NativeDatabase.memory())` dans `setUp`, `db.close()` dans `tearDown`.
- SyncService : mocks du remote (mocktail) et de la connectivité via un `StreamController<bool>` ; vérifier l'ordre des ops, le retry et l'idempotence.
- Scénario manuel de démo : mode avion → créer un spot avec photo → badge « en attente » → réseau revenu → spot visible sur un 2e appareil.
