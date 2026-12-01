---
name: testing
description: Stratégie et recettes de tests SpotShare — tests unitaires (use cases, repositories, notifiers Riverpod), tests de widgets (fiche spot, formulaire, carte, feed), Drift en mémoire, mocks Firebase, tests des règles Firestore sur émulateur, couverture. À utiliser pour écrire, corriger ou lancer des tests.
---

# Tests

## Ce qui est attendu
| Cible | Type | Outils |
|---|---|---|
| Use cases (validation, délégation) | unit | `mocktail` |
| Repositories impl (mapping, Failure, offline) | unit | `fake_cloud_firestore`, Drift mémoire, mocks |
| Notifiers / controllers (séquence d'états) | unit | `ProviderContainer.test` + overrides |
| Value objects, validators, haversine, mappers | unit | pur Dart |
| Fiche spot, formulaire de création, carte, feed card, like button | widget | `pumpApp` + overrides |
| Règles Firestore / Storage | rules | `@firebase/rules-unit-testing` + émulateur |
| Functions | unit/intégration | vitest/jest + émulateur |

Objectif : au moins **70 % de couverture sur `domain/` et `data/`** ; chaque bug corrigé reçoit un test de non-régression.

## Dev dependencies
`flutter pub add --dev mocktail fake_cloud_firestore firebase_auth_mocks` (Drift en mémoire via `drift/native.dart`, déjà fourni par `drift`).

## Conventions
- `test/` est le **miroir** de `lib/` ; fichiers `*_test.dart`.
- Noms de tests en anglais, sous forme de phrase de comportement : `'emits loading then data when repository succeeds'`.
- Structure **Arrange / Act / Assert** ; `group()` par méthode ; `setUp` pour construire le SUT.
- Mocks dans `test/helpers/mocks.dart` (`class MockSpotRepository extends Mock implements SpotRepository {}`), fixtures dans `test/helpers/fixtures.dart`.
- `registerFallbackValue(...)` dans `setUpAll` pour les types custom utilisés avec `any()`.

## Recettes

### Notifier Riverpod
```dart
test('toggle like is optimistic and rolls back on failure', () async {
  final repo = MockSocialRepository();
  when(() => repo.toggleLike(any(), liked: any(named: 'liked')))
      .thenAnswer((_) async => const Err(NetworkFailure()));
  final container = ProviderContainer.test(overrides: [
    socialRepositoryProvider.overrideWithValue(repo),
    initialLikeStateProvider('s1').overrideWithValue(const LikeState(liked: false, count: 3)),
  ]);
  final states = <LikeState>[];
  container.listen(spotLikeControllerProvider('s1'), (_, next) => states.add(next), fireImmediately: true);

  await container.read(spotLikeControllerProvider('s1').notifier).toggle();

  expect(states.map((s) => s.liked), [false, true, false]); // initial, optimiste, rollback
});
```
`ProviderContainer.test` (Riverpod 3) dispose automatiquement le container en fin de test.

Pour un `AsyncNotifier`, attendre `container.read(provider.future)` et vérifier les transitions `AsyncLoading` → `AsyncData` / `AsyncError` via `listen`.

### Repository + Firestore factice
```dart
final firestore = FakeFirebaseFirestore();
await firestore.collection('spots').doc('s1').set(spotJsonFixture);
final repo = SpotRepositoryImpl(remote: SpotRemoteDataSource(firestore), local: db.spotDao, ...);
```

### Drift en mémoire
```dart
late AppDatabase db;
setUp(() => db = AppDatabase(NativeDatabase.memory()));
tearDown(() => db.close());
```

### Widget test avec helper `pumpApp`
```dart
// test/helpers/pump_app.dart
extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget, {List<Override> overrides = const [], Locale locale = const Locale('fr')}) {
    return pumpWidget(ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.light(), darkTheme: AppTheme.dark(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: widget,
      ),
    ));
  }
}
```
```dart
testWidgets('create form shows errors and disables submit when title is empty', (tester) async {
  await tester.pumpApp(const SpotEditorPage(), overrides: [ /* repo mock, location mock */ ]);
  await tester.enterText(find.byKey(const Key('spotEditor.title')), 'a');
  await tester.pump();
  expect(find.text('Le titre doit contenir entre 3 et 80 caractères'), findsOneWidget);
  final button = tester.widget<FilledButton>(find.byKey(const Key('spotEditor.submit')));
  expect(button.onPressed, isNull);
});
```
- Utiliser des **`Key` stables** (`'feature.element'`) sur les éléments testés.
- `CachedNetworkImage` en test : overrider l'URL par une image locale, ou injecter un `imageBuilder`. Sinon, `HttpOverrides` renvoie 400 et l'`errorWidget` s'affiche, ce qui est acceptable si c'est ce qu'on attend.
- Carte : `GoogleMap` ne s'exécute pas sous `flutter test`. Overrider le builder de carte par un widget factice et tester la logique autour (filtres, bottom sheet, liste).
- Animations : `pumpAndSettle()` (avec un timeout si un loader tourne en continu, sinon `pump(const Duration(milliseconds: 300))`).
- Tester les 3 états (loading, data, error) des pages via des overrides de `StreamProvider`/`AsyncNotifier` (`overrideWith((ref) => Stream.value(...))`).

### Golden tests (optionnel, utile pour clair/sombre)
`matchesGoldenFile('goldens/spot_card_dark.png')` ; mise à jour avec `flutter test --update-goldens`. Générer les goldens sur une seule OS (les rendus de police diffèrent).

### Règles Firestore
`functions/` (ou dossier `rules-test/`) : `@firebase/rules-unit-testing` + vitest.
```ts
const env = await initializeTestEnvironment({ projectId: 'demo-spotshare', firestore: { rules: readFileSync('firestore.rules', 'utf8') } });
const alice = env.authenticatedContext('alice').firestore();
await assertFails(setDoc(doc(alice, 'spots/s1'), { ...validSpot, authorId: 'bob' }));   // usurpation
await assertFails(updateDoc(doc(alice, 'spots/own'), { likesCount: 999 }));              // compteurs
await assertSucceeds(setDoc(doc(alice, 'spots/s2'), { ...validSpot, authorId: 'alice' }));
```
Lancement : `firebase emulators:exec --only firestore "npm --prefix functions test"`.

## Commandes
```bash
flutter test                                   # tout
flutter test test/features/feed                # un dossier
flutter test --name "rolls back"               # par nom
flutter test --coverage                        # => coverage/lcov.info
# Rapport HTML (lcov installé : brew install lcov / choco install lcov) :
lcov --remove coverage/lcov.info '**/*.g.dart' '**/*.freezed.dart' '**/l10n/**' -o coverage/lcov.info
genhtml coverage/lcov.info -o coverage/html
```
Sans `lcov` sur Windows : `dart pub global activate test_cov_console` puis `test_cov_console`.
