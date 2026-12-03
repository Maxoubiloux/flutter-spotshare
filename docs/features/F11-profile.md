# F11 — Profil utilisateur (avatar, bio, préférences)

> **Enablers** : F10 · **Débloque** : F12, F17, F40 · **Branche** : `feature/f11-profile`
> **Skills à lire** : `architecture`, `riverpod-state` (§AsyncNotifier), `firebase-backend` (§Modèle, règles `users`), `media-annotation` (§Capture, §Upload), `ui-guidelines`

## 1. Objectif & exigences du sujet
Créer automatiquement le profil Firestore à la première connexion, l'afficher et permettre son édition (avatar, pseudo, bio, préférences de langue et de thème).
Exigences couvertes : §2.1 « Gestion du profil : consultation et édition (avatar, bio, préférences) » ; §4.2 Firestore pour les données de profil.

## 2. Contrats
**Consommés** : `currentUserIdProvider`, `authStateProvider`, `signOutProvider` (F10), `SubmitState`, `firestoreProvider`, `firebaseStorageProvider`, `Routes.profileEdit`, `Routes.settings`.

**Fournis** (`lib/features/profile/`) :
```dart
// domain/entities/user_profile.dart
enum AppThemePreference { system, light, dark }
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String uid,
    required String displayName,
    @Default('') String bio,
    String? avatarUrl,
    String? locale,                                  // 'fr' | 'en' | null (= système)
    @Default(AppThemePreference.system) AppThemePreference themeMode,
    @Default(0) int spotsCount,
  }) = _UserProfile;
}

// domain/repositories/profile_repository.dart
abstract interface class ProfileRepository {
  Stream<UserProfile?> watchProfile(String uid);
  Future<Result<void>> ensureProfile(AppUser user);       // crée users/{uid} si absent
  Future<Result<void>> updateProfile(String uid, {String? displayName, String? bio, String? locale, AppThemePreference? themeMode});
  Future<Result<String>> uploadAvatar(String uid, String localPath); // retourne l'URL
}
```
- Value object `Bio` (≤ 280) ; réutiliser `DisplayName` de F10.
- Use cases : `EnsureProfile`, `UpdateProfile`, `ChangeAvatar` (upload puis `updateProfile(avatarUrl)`).
- `ensureProfile` est appelé par un `ref.listen(authStateProvider, ...)` dans `ProfileBootstrapper` (provider non autoDispose lu une fois dans `app.dart`).
- Providers : `profileRepositoryProvider`, `myProfileProvider` (`StreamProvider<UserProfile?>` sur `currentUserIdProvider`), `userProfileProvider` (`StreamProvider.autoDispose.family<UserProfile?, String>`), `editProfileControllerProvider` (`Notifier<SubmitState>`).

Pages et widgets :
- `ProfilePage` (onglet `/profile`) : `ProfileHeader` (avatar, pseudo, bio, compteur de spots), boutons « Modifier » et « Réglages », bouton déconnexion. **F17 ajoutera les onglets « Mes spots / Mes favoris » sous l'en-tête** : prévoir un `Expanded` vide avec un commentaire `// F17: dashboard tabs`.
- `EditProfilePage` (`/profile/edit`) : `AvatarPicker` (galerie ou caméra via `image_picker`, `maxWidth: 512`, `imageQuality: 85`), champs pseudo et bio (validation temps réel), bouton enregistrer.
- `UserAvatar({String? url, required String name, double radius})` réutilisable (initiale si pas d'image) — utilisé par F15 et F16.

## 3. Fichiers à créer
```
lib/features/profile/domain/entities/user_profile.dart
lib/features/profile/domain/value_objects/bio.dart
lib/features/profile/domain/repositories/profile_repository.dart
lib/features/profile/domain/usecases/{ensure_profile,update_profile,change_avatar}.dart
lib/features/profile/data/dtos/user_profile_dto.dart
lib/features/profile/data/mappers/user_profile_mapper.dart
lib/features/profile/data/datasources/profile_remote_data_source.dart
lib/features/profile/data/datasources/avatar_storage_data_source.dart
lib/features/profile/data/repositories/profile_repository_impl.dart
lib/features/profile/presentation/profile_providers.dart
lib/features/profile/presentation/controllers/{edit_profile_controller,profile_bootstrapper}.dart
lib/features/profile/presentation/pages/{profile_page,edit_profile_page}.dart
lib/features/profile/presentation/widgets/{profile_header,avatar_picker,user_avatar}.dart
test/features/profile/domain/usecases/{update_profile_test,change_avatar_test}.dart
test/features/profile/data/repositories/profile_repository_impl_test.dart
test/features/profile/presentation/controllers/edit_profile_controller_test.dart
test/features/profile/presentation/pages/edit_profile_page_test.dart
```

## 4. Backend
- Document `users/{uid}` : `displayName`, `bio`, `avatarUrl`, `locale`, `themeMode`, `createdAt` (`serverTimestamp`), `spotsCount` (écrit par Function en F33). Voir `data-model.md`.
- Storage : `avatars/{uid}/avatar.jpg` (`contentType: image/jpeg`).
- Ajouter dans `firestore.rules` le bloc `match /users/{uid}` (sans la sous-collection `favorites`, ajoutée en F14) et dans `storage.rules` le bloc `match /avatars/{uid}/{file}`, copiés de `references/firestore-rules.md`.
- Pas de Function ici : le document est créé côté client par `EnsureProfile` (autorisé par les règles `isSelf`).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `profileTitle` | Mon profil | My profile |
| `profileEdit` | Modifier le profil | Edit profile |
| `profileBio` | Bio | Bio |
| `profileBioHint` | Parlez de vos spots préférés | Tell us about your favourite spots |
| `profileChangeAvatar` | Changer la photo | Change photo |
| `profileFromCamera` | Appareil photo | Camera |
| `profileFromGallery` | Galerie | Gallery |
| `profileSaved` | Profil mis à jour | Profile updated |
| `profileSpotsCount` | `{count, plural, =0{Aucun spot} =1{1 spot} other{{count} spots}}` | `{count, plural, =0{No spots} =1{1 spot} other{{count} spots}}` |
| `validationBio` | 280 caractères maximum | 280 characters maximum |

## 6. Étapes (1 commit chacune)
1. Entité, value object, interface, use cases + tests → `feat(profile): add profile domain`
2. DTO, mapper, datasources, repository impl + tests (`fake_cloud_firestore`) → `feat(profile): implement firestore profile repository`
3. Règles `users` + `avatars` → `feat(firestore): add users and avatars security rules`
4. `ProfileBootstrapper` (création du doc à la connexion) → `feat(profile): create profile document on first sign-in`
5. `ProfilePage` + `ProfileHeader` + `UserAvatar` → `feat(profile): add profile page`
6. `EditProfilePage` + `AvatarPicker` + controller + tests → `feat(profile): add profile editing with avatar upload`

## 7. Critères d'acceptation
- [ ] Un nouvel utilisateur a un document `users/{uid}` après sa première connexion (email ou Google).
- [ ] Modifier la bio ne reconstruit que l'en-tête (`select` sur `myProfileProvider`).
- [ ] L'avatar s'affiche via `CachedNetworkImage` avec `memCacheWidth`.
- [ ] Refus de permission caméra/galerie : message + bouton « Ouvrir les réglages ».

## 8. Tests attendus
- `update_profile_test.dart` : `'rejects a bio longer than 280 characters'`, `'delegates valid changes to repository'`.
- `change_avatar_test.dart` : `'uploads then saves the avatar url'`, `'does not update profile when upload fails'`.
- `profile_repository_impl_test.dart` : `'ensureProfile creates the document only once'`, `'watchProfile maps the document to UserProfile'`.
- `edit_profile_controller_test.dart` : `'emits loading then success on save'`.
- `edit_profile_page_test.dart` : `'shows bio error when text exceeds 280 characters'`.

## 9. Questions de soutenance probables
- Pourquoi créer le profil côté client plutôt qu'avec une Function ? Qu'est-ce qui l'empêche d'écrire `spotsCount` ?
- Comment `myProfileProvider` se met-il à jour quand l'utilisateur change ?
- Pourquoi redimensionner l'avatar dès la capture ?
