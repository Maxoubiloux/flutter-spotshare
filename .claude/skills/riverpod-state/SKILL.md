---
name: riverpod-state
description: Gestion d'état Riverpod 3 de SpotShare (Notifier, AsyncNotifier, StreamProvider, family, autoDispose, select, AsyncValue, mises à jour optimistes). À utiliser pour écrire ou relire un controller, un provider ou un ConsumerWidget, ou pour corriger des rebuilds inutiles.
---

# Riverpod 3 : conventions SpotShare

Package : `flutter_riverpod` (v3). Providers **écrits à la main**, sans `riverpod_generator`. C'est plus explicite et plus facile à justifier en soutenance. `ProviderScope` est à la racine de `main.dart`.

## Quel provider choisir
| Besoin | Provider |
|---|---|
| Dépendance / service (repo, use case, Firestore) | `Provider<T>` |
| Lecture d'un stream (feed, spot, commentaires) | `StreamProvider.autoDispose(.family)` |
| Chargement asynchrone + actions (profil, détail) | `AsyncNotifierProvider` (+ `.family` pour un id) |
| État synchrone + actions (formulaire, filtre carte, thème, langue) | `NotifierProvider` |
| Valeur dérivée (spots filtrés par rayon) | `Provider` qui `watch` d'autres providers |

`StateProvider`, `StateNotifierProvider` et `ChangeNotifierProvider` sont legacy : **interdits**.

## Patterns de référence

### AsyncNotifier avec actions
```dart
class ProfileController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() async {
    final uid = ref.watch(currentUserIdProvider); // rebuild auto si l'utilisateur change
    return ref.watch(getProfileProvider).call(uid).then(_unwrap);
  }

  Future<void> updateBio(String bio) async {
    state = const AsyncLoading<UserProfile>().copyWithPrevious(state); // garde l'ancienne donnée affichée
    state = await AsyncValue.guard(() async {
      final result = await ref.read(updateProfileProvider).call(bio: bio);
      return _unwrap(result);
    });
  }
}
final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile>(ProfileController.new);

T _unwrap<T>(Result<T> r) => switch (r) {
      Success(:final value) => value,
      Err(:final failure) => throw failure, // devient AsyncError
    };
```

### Family (paramètre) : Riverpod 3
```dart
class SpotLikeController extends Notifier<LikeState> {
  SpotLikeController(this.spotId);
  final String spotId;

  @override
  LikeState build() => ref.watch(initialLikeStateProvider(spotId));

  Future<void> toggle() async {
    final previous = state;
    state = previous.toggled(); // optimiste : l'UI répond instantanément
    final result = await ref.read(toggleLikeProvider).call(spotId, liked: state.liked);
    if (result is Err) state = previous; // rollback
  }
}
final spotLikeControllerProvider =
    NotifierProvider.autoDispose.family<SpotLikeController, LikeState, String>(SpotLikeController.new);
```

### Formulaire : état sealed explicite Initial / Loading / Data / Error
```dart
sealed class SubmitState { const SubmitState(); }
final class SubmitInitial extends SubmitState { const SubmitInitial(); }
final class SubmitLoading extends SubmitState { const SubmitLoading(); }
final class SubmitSuccess extends SubmitState { const SubmitSuccess(this.spotId); final String spotId; }
final class SubmitFailure extends SubmitState { const SubmitFailure(this.failure); final Failure failure; }
```
L'énoncé exige ces 4 cas : utiliser `AsyncValue` pour les lectures, et ce sealed pour les soumissions.

## Côté UI : règles de lecture
- `ref.watch` **uniquement dans `build`**. `ref.read(x.notifier).action()` **uniquement dans les callbacks**.
- `ref.listen` dans `build` pour les effets de bord : snackbar d'erreur, navigation après succès, haptique.
- Consommer `AsyncValue` avec un **`switch` exhaustif** (pattern matching Dart 3), ou `.when(data:, loading:, error:)`. Jamais `.value!`.
- Afficher l'erreur via `AppErrorView` avec un bouton retry (`ref.invalidate(provider)`).

```dart
ref.listen(createSpotControllerProvider, (prev, next) {
  switch (next) {
    case SubmitSuccess(:final spotId): context.go(Routes.spot(spotId));
    case SubmitFailure(:final failure): context.showError(failure.toL10n(context));
    default: break;
  }
});
```

## Rebuilds chirurgicaux (critère noté)
1. **Descendre le `Consumer` au plus bas** : la page est un `StatelessWidget` ; seul le `LikeButton` est un `ConsumerWidget`.
2. **`select`** pour n'écouter qu'un champ : `ref.watch(spotProvider(id).select((s) => s.value?.likesCount))`.
3. Passer des **ids** aux widgets enfants plutôt que des objets entiers quand l'enfant a son propre provider.
4. `const` sur tous les sous-arbres statiques : ils ne sont pas reconstruits.
5. Vérifier avec DevTools, onglet *Performance* → « Track widget rebuilds » : un tap sur favori ne doit rebuild que le bouton.

## autoDispose et cycle de vie
- `autoDispose` par défaut pour tout ce qui est lié à un écran (détail, formulaire, commentaires).
- Pas d'`autoDispose` pour l'état global : session, thème, langue, connectivité, base Drift.
- `ref.onDispose(() => sub.cancel())` pour tout `StreamSubscription` ou `Timer` créé dans un Notifier.
- Après un `await` dans un Notifier, vérifier `ref.mounted` (Riverpod 3) avant de modifier `state`.

## Anti-patterns refusés en revue
- `setState` pour un état métier, ou un `StatefulWidget` qui encapsule toute une page.
- `ref.read` dans `build` (l'UI ne se met plus à jour).
- Logique métier dans un widget : elle va dans un use case ou un Notifier.
- Notifier qui appelle directement Firestore : passer par le use case et le repository.
- Provider global mutable non testable (singleton statique).

## Tests
Voir le skill `testing` : `ProviderContainer.test(overrides: [...])`, `container.listen` pour capturer la séquence d'états loading → data.
