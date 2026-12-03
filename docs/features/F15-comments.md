# F15 — Commentaires

> **Enablers** : F05, F10 · **Débloque** : F20, F21, F34, F40 · **Branche** : `feature/f15-comments`
> **Skills à lire** : `architecture`, `riverpod-state`, `firebase-backend` (+ `functions.md`), `ui-guidelines` (§7, §10), `testing`

## 1. Objectif & exigences du sujet
Lire en temps réel et rédiger des commentaires sur un spot, depuis le feed (bottom sheet) ou la fiche, et supprimer ses propres commentaires.
Exigences couvertes : §2.5 « rédaction de commentaires interactifs » ; §2.2 commentaires directement depuis le flux ; §4.2 Firestore temps réel ; §4.3 Function (compteur + modération simple).

## 2. Contrats
**Consommés** : `authStateProvider` (F10 : `AppUser.displayName` / `photoUrl` servent d'`authorName` / `authorAvatar`), `SubmitState` (F10), `uuidProvider`, `clockProvider`, `firestoreProvider`.
L'avatar du commentaire est un `CircleAvatar` simple dans `CommentTile` (pas de dépendance à F11).

**Fournis** (`lib/features/social/`) :
```dart
// domain/entities/comment.dart
@freezed
abstract class Comment with _$Comment {
  const factory Comment({
    required String id, required String spotId, required String authorId,
    required String authorName, String? authorAvatar,
    required String text, required DateTime createdAt,
    @Default(false) bool isPendingSync,
  }) = _Comment;
}

// domain/repositories/comment_repository.dart
abstract interface class CommentRepository {
  Stream<List<Comment>> watchComments(String spotId, {int limit = 50});
  Future<Result<Comment>> addComment(Comment comment);   // id généré côté client (uuid)
  Future<Result<void>> deleteComment({required String spotId, required String commentId});
}
```
- Value object `CommentText` : 1 à 500 caractères après `trim()`.
- Use cases : `AddComment` (construit le `Comment` avec uuid, auteur et date, valide), `DeleteComment`.
- Providers : `commentRepositoryProvider`, `commentsProvider` (`StreamProvider.autoDispose.family<List<Comment>, String>`), `commentComposerControllerProvider` (`NotifierProvider.autoDispose.family<…, SubmitState, String>`).
- Widgets :
  - **`CommentButton({required String spotId, CommentButtonStyle style})`** : icône + `commentsCount` (via `spotProvider(spotId).select(...)`), ouvre la sheet ;
  - **`CommentsSheet.show(BuildContext context, String spotId)`** : `DraggableScrollableSheet` contenant `CommentsList` (`ListView.builder`, `reverse: false`, plus récents en haut) et `CommentComposer` (`TextField` + bouton envoyer désactivé si vide / en cours) ;
  - `CommentTile` (avatar, nom, date relative localisée `DateFormat`, texte, suppression par appui long si auteur).

## 3. Fichiers à créer
```
lib/features/social/domain/entities/comment.dart
lib/features/social/domain/value_objects/comment_text.dart
lib/features/social/domain/repositories/comment_repository.dart
lib/features/social/domain/usecases/{add_comment,delete_comment}.dart
lib/features/social/data/dtos/comment_dto.dart
lib/features/social/data/mappers/comment_mapper.dart
lib/features/social/data/datasources/comment_remote_data_source.dart
lib/features/social/data/repositories/comment_repository_impl.dart
lib/features/social/presentation/controllers/comment_composer_controller.dart
lib/features/social/presentation/widgets/{comment_button,comments_sheet,comments_list,comment_composer,comment_tile}.dart
lib/features/social/presentation/social_providers.dart     (ajouter les providers)
functions/src/aggregates.ts                                 (ajouter onCommentCreated / onCommentDeleted)
test/features/social/domain/usecases/add_comment_test.dart
test/features/social/data/repositories/comment_repository_impl_test.dart
test/features/social/presentation/controllers/comment_composer_controller_test.dart
test/features/social/presentation/widgets/comments_sheet_test.dart
```

## 4. Backend
- Firestore : `spots/{spotId}/comments/{commentId}` `{ authorId, authorName, authorAvatar, text, createdAt }`.
- Règles : bloc `match /comments/{commentId}` de `references/firestore-rules.md` (create par l'auteur, 1–500 caractères, pas d'update, delete par l'auteur).
- Functions : `onCommentCreated` (`commentsCount + 1` ; si le texte contient un mot d'une petite liste interdite, le document est supprimé) et `onCommentDeleted` (`commentsCount - 1`). Export dans `index.ts`.

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `commentsTitle` | Commentaires | Comments |
| `commentsEmpty` | Soyez le premier à commenter | Be the first to comment |
| `commentsHint` | Ajouter un commentaire… | Add a comment… |
| `commentsSend` | Envoyer | Send |
| `commentsDelete` | Supprimer le commentaire | Delete comment |
| `commentsCount` | `{count, plural, =0{Aucun commentaire} =1{1 commentaire} other{{count} commentaires}}` | `{count, plural, =0{No comments} =1{1 comment} other{{count} comments}}` |
| `validationComment` | Entre 1 et 500 caractères | 1 to 500 characters |

## 6. Étapes (1 commit chacune)
1. Entité, value object, interface, use cases + tests → `feat(social): add comment domain`
2. DTO, mapper, datasource, repository impl + tests → `feat(social): implement firestore comment repository`
3. Règles + Functions compteur/modération → `feat(functions): maintain comments count with basic moderation`
4. Controller du composer + tests → `feat(social): add comment composer controller`
5. `CommentButton`, `CommentsSheet` et sous-widgets + test → `feat(social): add comments bottom sheet`

## 7. Critères d'acceptation
- [ ] Un commentaire envoyé apparaît instantanément et sur un second appareil en temps réel.
- [ ] Le clavier ne masque pas le champ (`MediaQuery.viewInsetsOf` dans la sheet).
- [ ] Liste en `ListView.builder`, avatars en `CachedNetworkImage` avec `memCacheWidth`.
- [ ] Le champ est vidé après succès ; erreur traduite sinon.

## 8. Tests attendus
- `add_comment_test.dart` : `'rejects blank text'`, `'rejects text longer than 500 characters'`, `'builds comment with client uuid and author'`.
- `comment_repository_impl_test.dart` : `'watchComments returns newest first'`, `'addComment writes document with given id'`.
- `comment_composer_controller_test.dart` : `'emits loading then success and clears state'`.
- `comments_sheet_test.dart` : `'shows empty state then the new comment after sending'`.

## 9. Questions de soutenance probables
- Pourquoi l'id du commentaire est-il généré côté client ?
- Comment la sheet se met-elle à jour en temps réel ?
- Pourquoi la modération est-elle faite dans une Function plutôt que dans l'app ?
