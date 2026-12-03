# F10 — Authentification email + Google

> **Enablers** : F03 · **Débloque** : F11, F14, F15, F16, F33 · **Branche** : `feature/f10-auth`
> **Skills à lire** : `firebase-backend` (§Auth), `architecture`, `riverpod-state` (§Formulaire), `ui-guidelines` (§10), `testing`

## 1. Objectif & exigences du sujet
Permettre la création de compte et la connexion par email/mot de passe ou Google, la réinitialisation du mot de passe, la déconnexion, et protéger les routes.
Exigences couvertes : §2.1 « Création de compte & Connexion » (email/mot de passe + OAuth) ; §4.1 Firebase Authentication avec persistance des jetons ; grille §3 « Authentification Firebase sécurisée avec gestion des sessions ».

## 2. Contrats
**Consommés** : `AppUser`, `authStateProvider`, `currentUserIdProvider` (stub F03), `Routes`, `firebaseAuthProvider` (F01), `AppErrorView`, `context.l10n`.

**Fournis** (`lib/features/auth/`) :
```dart
// domain/repositories/auth_repository.dart
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  Future<Result<AppUser>> signInWithEmail({required String email, required String password});
  Future<Result<AppUser>> signUpWithEmail({required String email, required String password, required String displayName});
  Future<Result<AppUser>> signInWithGoogle();
  Future<Result<void>> sendPasswordReset(String email);
  Future<Result<void>> signOut();
}
```
- Value objects `Email` et `Password` (`domain/value_objects/credentials.dart`) : `static ValidationFailure? validate(String)` — email au format `^[^@\s]+@[^@\s]+\.[^@\s]+$`, mot de passe ≥ 8 caractères ; `DisplayName` 2 à 40 caractères.
- Use cases : `SignInWithEmail`, `SignUpWithEmail`, `SignInWithGoogle`, `SendPasswordReset`, `SignOut` (valident avant d'appeler le repository).
- `authStateProvider` : **remplacer le stub** par `ref.watch(authRepositoryProvider).authStateChanges()`.
- `AuthFormController` : `Notifier<SubmitState>` avec `SubmitState` sealed (`SubmitInitial`, `SubmitLoading`, `SubmitSuccess`, `SubmitFailure(Failure)`) défini dans `lib/core/state/submit_state.dart` (**réutilisé** par F11, F15, F16, F33). Méthodes : `signIn`, `signUp`, `signInWithGoogle`, `sendReset`.
- `signOutProvider` exposé pour le bouton de déconnexion (utilisé en F11).

Data :
- `FirebaseAuthDataSource` (wrap `FirebaseAuth` + `GoogleSignIn`).
- `AuthRepositoryImpl` : mappe `User` → `AppUser`, et `FirebaseAuthException.code` → `AuthFailure(code)` : `invalid-credential`, `email-already-in-use`, `weak-password`, `user-disabled`, `too-many-requests`, `network-request-failed` (→ `NetworkFailure`). `signUp` appelle `updateDisplayName`.
- Google : `google_sign_in` 7.x (`GoogleSignIn.instance.initialize()` puis `authenticate()`), `GoogleAuthProvider.credential(idToken:)`, `signInWithCredential`. Annulation par l'utilisateur → `AuthFailure('cancelled')`, affichée sans message d'erreur.

Pages (`presentation/pages/`) : `LoginPage`, `RegisterPage`, `ForgotPasswordPage`. Widgets : `EmailField`, `PasswordField` (bouton afficher/masquer — `setState` toléré, état visuel local), `GoogleSignInButton`, `AuthSubmitButton` (spinner si `SubmitLoading`), `AuthHeader`.

## 3. Fichiers à créer
```
lib/core/state/submit_state.dart
lib/features/auth/domain/value_objects/credentials.dart
lib/features/auth/domain/repositories/auth_repository.dart
lib/features/auth/domain/usecases/{sign_in_with_email,sign_up_with_email,sign_in_with_google,send_password_reset,sign_out}.dart
lib/features/auth/data/datasources/firebase_auth_data_source.dart
lib/features/auth/data/mappers/app_user_mapper.dart
lib/features/auth/data/repositories/auth_repository_impl.dart
lib/features/auth/presentation/auth_providers.dart            (compléter)
lib/features/auth/presentation/controllers/auth_form_controller.dart
lib/features/auth/presentation/pages/{login_page,register_page,forgot_password_page}.dart
lib/features/auth/presentation/widgets/{email_field,password_field,google_sign_in_button,auth_submit_button,auth_header}.dart
test/features/auth/domain/value_objects/credentials_test.dart
test/features/auth/domain/usecases/sign_in_with_email_test.dart
test/features/auth/domain/usecases/sign_up_with_email_test.dart
test/features/auth/data/repositories/auth_repository_impl_test.dart
test/features/auth/presentation/controllers/auth_form_controller_test.dart
test/features/auth/presentation/pages/login_page_test.dart
```
Brancher `LoginPage`, `RegisterPage`, `ForgotPasswordPage` dans `app_router.dart` à la place des placeholders.

## 4. Backend
- Console Firebase : fournisseurs Email/Mot de passe et Google activés ; empreintes SHA-1/SHA-256 debug (et release en F41) ajoutées ; `REVERSED_CLIENT_ID` dans `ios/Runner/Info.plist`.
- Le document `users/{uid}` est créé en F11 (pas ici).

## 5. Clés ARB (FR / EN)
| Clé | FR | EN |
|---|---|---|
| `authSignInTitle` | Connexion | Sign in |
| `authSignUpTitle` | Créer un compte | Create an account |
| `authEmail` | Email | Email |
| `authPassword` | Mot de passe | Password |
| `authDisplayName` | Pseudo | Display name |
| `authSignIn` | Se connecter | Sign in |
| `authSignUp` | S'inscrire | Sign up |
| `authWithGoogle` | Continuer avec Google | Continue with Google |
| `authForgotPassword` | Mot de passe oublié ? | Forgot password? |
| `authResetSent` | Email de réinitialisation envoyé | Reset email sent |
| `authNoAccount` | Pas encore de compte ? | No account yet? |
| `authSignOut` | Se déconnecter | Sign out |
| `validationEmail` | Email invalide | Invalid email |
| `validationPassword` | 8 caractères minimum | At least 8 characters |
| `validationDisplayName` | Entre 2 et 40 caractères | 2 to 40 characters |
| `authErrorInvalidCredential` | Email ou mot de passe incorrect | Wrong email or password |
| `authErrorEmailInUse` | Cet email est déjà utilisé | This email is already in use |
| `authErrorTooManyRequests` | Trop de tentatives, réessayez plus tard | Too many attempts, try again later |

## 6. Étapes (1 commit chacune)
1. `SubmitState` + value objects + tests → `feat(auth): add credentials validation and submit state`
2. `AuthRepository` + use cases + tests → `feat(auth): add auth domain`
3. Datasource + repository impl + mapping d'erreurs + tests (`firebase_auth_mocks`) → `feat(auth): implement firebase auth repository`
4. `authStateProvider` réel + controller + tests → `feat(auth): wire session and auth form controller`
5. `LoginPage` + widgets + test widget → `feat(auth): add sign-in page`
6. `RegisterPage`, `ForgotPasswordPage` → `feat(auth): add sign-up and password reset pages`
7. Google Sign-In (config Android/iOS + bouton) → `feat(auth): add google sign-in`

## 7. Critères d'acceptation
- [ ] Session persistée : tuer et relancer l'app garde l'utilisateur connecté.
- [ ] Un utilisateur non connecté ne peut ouvrir aucune route privée (vérifié avec un deep link `/spot/x`).
- [ ] Validation en temps réel (`AutovalidateMode.onUserInteraction`), bouton désactivé pendant `SubmitLoading`.
- [ ] Les erreurs Firebase sont affichées traduites via `ref.listen` + snackbar, jamais le code brut.
- [ ] Mise en page lisible sur tablette (formulaire limité à 480 dp de large, centré).

## 8. Tests attendus
- `credentials_test.dart` : `'rejects malformed emails'`, `'rejects passwords shorter than 8 characters'`.
- `sign_in_with_email_test.dart` : `'does not call repository when email is invalid'`, `'delegates valid credentials to repository'`.
- `auth_repository_impl_test.dart` : `'maps invalid-credential to AuthFailure'`, `'maps network-request-failed to NetworkFailure'`, `'emits AppUser on authStateChanges after sign in'`.
- `auth_form_controller_test.dart` : `'emits loading then success'`, `'emits loading then failure'`.
- `login_page_test.dart` : `'shows validation error and disables submit for invalid email'`, `'shows spinner while submitting'`.

## 9. Questions de soutenance probables
- Où est stocké le jeton et comment est-il rafraîchi ?
- Comment le routeur sait-il que l'utilisateur s'est déconnecté ?
- Pourquoi un `SubmitState` sealed plutôt qu'`AsyncValue` pour un formulaire ?
