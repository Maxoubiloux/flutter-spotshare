# F16 — Notes et avis

> **Enablers** : F05, F10 · **Débloque** : F20, F21, F34, F40 · **Branche** : `feature/f16-ratings`
> **Skills à lire** : `architecture` (§Value objects), `riverpod-state`, `firebase-backend` (+ `functions.md`), `testing`

## 1. Objectif & exigences du sujet
Noter un spot de 1 à 5 étoiles avec un avis facultatif (une note par utilisateur, modifiable), afficher la note moyenne et la liste des avis de la communauté.
Exigences couvertes : §2.2 « notation directement depuis les cartes du flux » ; §2.3 « note moyenne » et « consultation des notes et avis déposés par la communauté » ; §4.3 agrégat calculé par Cloud Function.

## 2. Contrats
**Consommés** : `authStateProvider`, `currentUserIdProvider`, `SubmitState` (F10), `spotProvider` (F05), `firestoreProvider`, `clockProvider`.

**Fournis** (`lib/features/social/`) :
```dart
// domain/value_objects/rating_value.dart
extension type const RatingValue._(int value) {
  static Result<RatingValue> create(int v) =>
      v >= 1 && v <= 5 ? Success(RatingValue._(v)) : const Err(ValidationFailure('rating-range', field: 'rating'));
}

// domain/entities/review.dart
@freezed
abstract class Review with _$Review {
  const factory Review({
    required String spotId, required String userId, required String userName, String? userAvatar,
    required int value, String? comment, required DateTime createdAt,
  }) = _Review;
}

// domain/repositories/rating_repository.dart
abstract interface class RatingRepository {
  Stream<List<Review>> watchReviews(String spotId, {int limit = 20});
  Stream<Review?> watchMyReview({required String spotId, required String uid});
  Future<Result<void>> rate(Review review);                         // set sur ratings/{uid}
  Future<Result<void>> deleteMyReview({required String spotId, required String uid});
}
```
- Use case `RateSpot` : `call({required String spotId, required int value, String? comment})` → valide `RatingValue` et `comment` ≤ 500 caractères, construit la `Review` avec l'utilisateur courant.
- Providers : `ratingRepositoryProvider`, `rateSpotProvider`, `reviewsProvider` (`StreamProvider.autoDispose.family<List<Review>, String>`), `myReviewProvider` (family spotId), `rateControllerProvider` (`NotifierProvider.autoDispose.family<…, SubmitState, String>`).
- Widgets :
  - **`RatingStars({required double value, double size})`** : affichage seul (demi-étoiles), `const` possible ;
  - **`RatingSummary({required String spotId})`** : `RatingStars` + moyenne + nombre d'avis via `spotProvider(spotId).select((s) => (s.value?.ratingAvg, s.value?.ratingCount))` ;
  - **`RateButton({required String spotId, RateButtonStyle style})`** : icône étoile (pleine si déjà noté), ouvre `RateSpotSheet` ;
  - **`RateSpotSheet.show(context, spotId)`** : `StarPicker` (5 étoiles tapables, `Semantics`), champ avis facultatif, bouton valider (pré-rempli avec `myReviewProvider`) ;
  - **`ReviewsList({required String spotId})`** : `SliverList` des avis (pour la fiche F21) + état vide.

## 3. Fichiers à créer
```
lib/features/social/domain/value_objects/rating_value.dart
lib/features/social/domain/entities/review.dart
lib/features/social/domain/repositories/rating_repository.dart
lib/features/social/domain/usecases/rate_spot.dart
lib/features/social/data/dtos/review_dto.dart
lib/features/social/data/mappers/review_mapper.dart
lib/features/social/data/datasources/rating_remote_data_source.dart
lib/features/social/data/repositories/rating_repository_impl.dart
lib/features/social/presentation/controllers/rate_controller.dart
lib/features/social/presentation/widgets/{rating_stars,rating_summary,rate_button,rate_spot_sheet,star_picker,reviews_list}.dart
lib/features/social/presentation/social_providers.dart     (ajouter les providers)
functions/src/aggregates.ts                                 (ajouter onRatingWritten)
test/features/social/domain/value_objects/rating_value_test.dart
test/features/social/domain/usecases/rate_spot_test.dart
test/features/social/data/repositories/rating_repository_impl_test.dart
test/features/social/presentation/controllers/rate_controller_test.dart
test/features/social/presentation/widgets/rate_spot_sheet_test.dart
```

## 4. Backend
- Firestore : `spots/{spotId}/ratings/{uid}` `{ value: int 1..5, comment?, userName, userAvatar, createdAt }` — **un document par utilisateur**, donc une seule note possible, modifiable.
- Règles : bloc `match /ratings/{uid}` de `references/firestore-rules.md` (ajouter `userName`, `userAvatar` aux clés autorisées et `comment` ≤ 500).
- Function **`onRatingWritten`** (code de `functions.md`) : recalcule `ratingAvg` / `ratingCount` en transaction (création, modification et suppression).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `ratingTitle` | Noter ce spot | Rate this spot |
| `ratingYourReview` | Votre avis (facultatif) | Your review (optional) |
| `ratingSubmit` | Valider | Submit |
| `ratingAverage` | `{avg} sur 5` | `{avg} out of 5` |
| `ratingCount` | `{count, plural, =0{Aucun avis} =1{1 avis} other{{count} avis}}` | `{count, plural, =0{No reviews} =1{1 review} other{{count} reviews}}` |
| `ratingReviewsTitle` | Avis de la communauté | Community reviews |
| `ratingStarLabel` | `{n} étoile(s)` | `{n} star(s)` |
| `validationRating` | Choisissez une note entre 1 et 5 | Pick a rating from 1 to 5 |

## 6. Étapes (1 commit chacune)
1. `RatingValue`, `Review`, interface, `RateSpot` + tests → `feat(social): add rating domain`
2. DTO, mapper, datasource, repository impl + tests → `feat(social): implement firestore rating repository`
3. Règles `ratings` + Function `onRatingWritten` → `feat(functions): compute spot rating average`
4. `RateController` + tests → `feat(social): add rate controller`
5. Widgets (`RatingStars`, `RatingSummary`, `RateButton`, `RateSpotSheet`, `StarPicker`, `ReviewsList`) + test → `feat(social): add rating widgets`

## 7. Critères d'acceptation
- [ ] Noter deux fois le même spot met à jour la note existante, sans doublon.
- [ ] La moyenne affichée se met à jour quelques instants après la note (Function), sans rafraîchir la page.
- [ ] Le client n'écrit jamais `ratingAvg` / `ratingCount`.
- [ ] Étoiles accessibles (cibles ≥ 48 dp, libellés `Semantics`).

## 8. Tests attendus
- `rating_value_test.dart` : `'accepts 1 to 5'`, `'rejects 0 and 6'`.
- `rate_spot_test.dart` : `'returns ValidationFailure for 6 without calling repository'`, `'builds review for current user'`.
- `rating_repository_impl_test.dart` : `'rate writes ratings/{uid}'`, `'rating twice overwrites the same document'`.
- `rate_controller_test.dart` : `'emits loading then success'`.
- `rate_spot_sheet_test.dart` : `'submit is disabled until a star is selected'`.

## 9. Questions de soutenance probables
- Comment garantissez-vous une seule note par utilisateur ?
- Pourquoi une transaction dans `onRatingWritten` ?
- Qu'est-ce qu'un `extension type` et pourquoi l'utiliser pour `RatingValue` ?
