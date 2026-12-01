# Arborescence complète

```
lib/
├── main.dart                         # bootstrap : Firebase.initializeApp, emulators (debug), ProviderScope
├── app.dart                          # SpotShareApp : MaterialApp.router (theme, darkTheme, themeMode, locale, l10n)
├── core/
│   ├── error/        failure.dart, result.dart, exceptions.dart
│   ├── network/      connectivity_service.dart (stream online/offline)
│   ├── database/     app_database.dart (Drift), tables/*.dart, daos/*.dart
│   ├── router/       app_router.dart, routes.dart (constantes de chemins), router_refresh.dart
│   ├── theme/        app_theme.dart, app_colors.dart, app_spacing.dart (ThemeExtension)
│   ├── l10n/         l10n_extension.dart (context.l10n), locale_controller.dart
│   ├── di/           firebase_providers.dart, core_providers.dart (prefs, db, uuid, clock)
│   ├── utils/        validators.dart, debouncer.dart, geohash.dart, date_format.dart
│   └── widgets/      AppAsyncView, AppErrorView, AppLoader, AppEmptyState, ResponsiveScaffold
├── features/
│   ├── auth/         (sign in/up email + Google, session, redirect)
│   ├── profile/      (profil, avatar, bio, préférences, dashboard mes spots / favoris)
│   ├── feed/         (PageView vertical, FeedCard, actions inline)
│   ├── spot_detail/  (fiche, carrousel, plein écran, avis)
│   ├── spot_editor/  (formulaire, photo, annotation, localisation)
│   ├── map/          (google map, clusters, filtre rayon)
│   ├── social/       (likes, commentaires, notes, partage, deep links)
│   ├── sync/         (outbox, SyncService, indicateur offline)
│   └── settings/     (thème, langue)
│       Chaque feature :
│       ├── domain/
│       │   ├── entities/        spot.dart (freezed)
│       │   ├── value_objects/   rating.dart
│       │   ├── repositories/    spot_repository.dart (abstract interface class)
│       │   └── usecases/        get_nearby_spots.dart, create_spot.dart
│       ├── data/
│       │   ├── dtos/            spot_dto.dart (json_serializable)
│       │   ├── mappers/         spot_mapper.dart (extension toEntity / toDto)
│       │   ├── datasources/     spot_remote_data_source.dart, spot_local_data_source.dart
│       │   └── repositories/    spot_repository_impl.dart
│       └── presentation/
│           ├── spot_providers.dart          # câblage DI de la feature
│           ├── controllers/     spot_detail_controller.dart (Notifier / AsyncNotifier)
│           ├── pages/           spot_detail_page.dart (≤ 80 lignes de build)
│           └── widgets/         spot_header.dart, rating_bar.dart ...
└── l10n/  app_fr.arb, app_en.arb

test/                       # miroir exact de lib/
├── helpers/  pump_app.dart, mocks.dart, fixtures.dart
├── core/ ...
└── features/<feature>/{domain,data,presentation}/..._test.dart

functions/                  # Cloud Functions TypeScript
├── src/index.ts, src/geocode.ts, src/aggregates.ts
└── test/

firestore.rules  firestore.indexes.json  storage.rules  firebase.json  .firebaserc
env/dev.example.json  env/prod.example.json      # les vrais env/*.json sont gitignorés
```

## Conventions de nommage
- Fichiers en `snake_case.dart`, une classe publique principale par fichier.
- `XPage` = écran routé ; `XView` = sous-arbre d'une page ; `XTile`/`XCard` = élément de liste.
- Controllers : `XController` (Notifier) + `xControllerProvider`.
- Use cases au verbe : `CreateSpot`, `ToggleFavorite`, `WatchFeed`.
- Repositories : `SpotRepository` (domain) / `SpotRepositoryImpl` (data).
- DTO : `SpotDto` ; table Drift : `SpotsTable` → classe de ligne `SpotRow`.
