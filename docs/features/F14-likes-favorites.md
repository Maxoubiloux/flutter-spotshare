# F14 — Likes / favoris

> **Enablers** : F05, F10 · **Débloque** : F17, F20, F21, F34, F40 · **Branche** : `feature/f14-likes`
> **Skills à lire** : `riverpod-state` (§Family, §Rebuilds chirurgicaux), `architecture` (§Flux type), `firebase-backend` (+ `functions.md`), `ui-guidelines` (§6), `testing` (§Notifier)

## 1. Objectif & exigences du sujet
Ajouter / retirer un spot de ses favoris (« like ») depuis n'importe quel écran, avec une réponse instantanée (mise à jour optimiste + rollback) et un compteur maintenu côté serveur.
Exigences couvertes : §2.5 « Ajout/Retrait de spots dans les favoris (Likes) » ; §2.2 favoris directement depuis le feed ; §3.2 « interdiction de reconstruire une page entière pour le basculement d'un bouton favori » ; §4.3 logique serveur critique en Cloud Function.

Choix : **un like = un favori**. Un seul geste écrit `spots/{id}/likes/{uid}` (compteur public) **et** `users/{uid}/favorites/{spotId}` (liste « mes favoris », dénormalisée), dans un même `WriteBatch`.

## 2. Contrats
**Consommés** : `Spot` (F05), `currentUserIdProvider` (F10), `firestoreProvider`, `spotProvider` (F05).

**Fournis** (`lib/features/social/`) :
```dart
// domain/entities/like_state.dart
@freezed
abstract class LikeState with _$LikeState {
  const factory LikeState({required bool liked, required int count}) = _LikeState;
  const LikeState._();
  LikeState toggled() => LikeState(liked: !liked, count: count + (liked ? -1 : 1));
}

// domain/entities/favorite_spot.dart
@freezed
abstract class FavoriteSpot with _$FavoriteSpot {
  const factory FavoriteSpot({required String spotId, required String title, String? thumbUrl, required DateTime createdAt}) = _FavoriteSpot;
}

// domain/repositories/like_repository.dart
abstract interface class LikeRepository {
  Stream<bool> watchIsLiked({required String spotId, required String uid});
  Stream<List<FavoriteSpot>> watchFavorites(String uid);
  Future<Result<void>> setLiked({required Spot spot, required String uid, required bool liked});
}
```
- Use case `ToggleLike` : `call({required Spot spot, required bool liked})` (lit l'uid via le repository appelant ; retourne `AuthFailure` si non connecté).
- Providers (`lib/features/social/presentation/social_providers.dart`) :
  - `likeRepositoryProvider`, `toggleLikeProvider` ;
  - `isLikedProvider` : `StreamProvider.autoDispose.family<bool, String>` (spotId) ;
  - `favoritesProvider` : `StreamProvider.autoDispose<List<FavoriteSpot>>` (utilisé par F17) ;
  - `spotLikeControllerProvider` : `NotifierProvider.autoDispose.family<SpotLikeController, LikeState, String>`. `build()` combine `isLikedProvider(spotId)` et `spotProvider(spotId).select((s) => s.value?.likesCount ?? 0)`. `toggle()` : état optimiste → use case → rollback si `Err` + exposition de l'erreur (via un `lastErrorProvider` ou `ref.listen` côté widget). Vérifier `ref.mounted` après l'`await`.
- Widget **`LikeButton({required String spotId, LikeButtonStyle style})`** (`ConsumerWidget`) : icône cœur dans un `AnimatedSwitcher` (`ScaleTransition`, `ValueKey(liked)`), compteur, `HapticFeedback.lightImpact()`, `tooltip`, `Key('like.$spotId')`. Styles `overlay` (feed, icône blanche avec ombre) et `standard` (fiche). **C'est le seul widget reconstruit lors d'un like.**

## 3. Fichiers à créer
```
lib/features/social/domain/entities/{like_state,favorite_spot}.dart
lib/features/social/domain/repositories/like_repository.dart
lib/features/social/domain/usecases/toggle_like.dart
lib/features/social/data/dtos/favorite_dto.dart
lib/features/social/data/datasources/like_remote_data_source.dart
lib/features/social/data/repositories/like_repository_impl.dart
lib/features/social/presentation/social_providers.dart
lib/features/social/presentation/controllers/spot_like_controller.dart
lib/features/social/presentation/widgets/like_button.dart
functions/src/aggregates.ts            (créer : onLikeWritten)
test/features/social/domain/usecases/toggle_like_test.dart
test/features/social/data/repositories/like_repository_impl_test.dart
test/features/social/presentation/controllers/spot_like_controller_test.dart
test/features/social/presentation/widgets/like_button_test.dart
```

## 4. Backend
- Firestore : `spots/{spotId}/likes/{uid}` `{ createdAt }` ; `users/{uid}/favorites/{spotId}` `{ spotId, title, thumbUrl, createdAt }`.
- Règles à ajouter (copie de `references/firestore-rules.md`) : `match /likes/{uid}` (create/delete par soi, pas d'update) sous `spots/{spotId}` ; `match /favorites/{spotId}` (lecture/écriture par soi) sous `users/{uid}`.
- Function **`onLikeWritten`** (`functions/src/aggregates.ts`, code de `functions.md`) : `likesCount` ± 1 ; exportée dans `functions/src/index.ts`.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `likeAdd` | Ajouter aux favoris | Add to favourites |
| `likeRemove` | Retirer des favoris | Remove from favourites |
| `likeCount` | `{count, plural, =0{Aucun j'aime} =1{1 j'aime} other{{count} j'aime}}` | `{count, plural, =0{No likes} =1{1 like} other{{count} likes}}` |
| `likeError` | Impossible de mettre à jour le favori | Could not update favourite |

## 6. Étapes (1 commit chacune)
1. Entités, interface, use case + tests → `feat(social): add like domain`
2. Datasource (batch likes + favorites) + repository impl + tests → `feat(social): implement firestore like repository`
3. Règles `likes` / `favorites` + Function `onLikeWritten` → `feat(functions): maintain likes count`
4. `SpotLikeController` optimiste + tests → `feat(social): add optimistic like controller`
5. `LikeButton` animé + test widget → `feat(social): add animated like button`

## 7. Critères d'acceptation
- [ ] Taper sur le cœur change l'icône en < 1 frame, même avec un réseau lent.
- [ ] Échec réseau / règle → retour à l'état précédent + snackbar traduite.
- [ ] DevTools « Track widget rebuilds » : seul `LikeButton` est reconstruit.
- [ ] Le client n'écrit jamais `likesCount` (refusé par les règles).

## 8. Tests attendus
- `toggle_like_test.dart` : `'returns AuthFailure when no user is signed in'`, `'delegates to repository with the requested state'`.
- `like_repository_impl_test.dart` : `'liking writes like and favorite documents'`, `'unliking deletes both documents'`, `'watchFavorites returns newest first'`.
- `spot_like_controller_test.dart` : `'toggle is optimistic and rolls back on failure'` (séquence `[false, true, false]`), `'toggle keeps new state on success'`.
- `like_button_test.dart` : `'tapping toggles the icon and count'`.

## 9. Questions de soutenance probables
- Pourquoi le compteur est-il calculé par une Function et pas par le client ?
- Montrez qu'un like ne reconstruit pas toute la carte du feed.
- Que se passe-t-il si deux appareils likent en même temps ?
