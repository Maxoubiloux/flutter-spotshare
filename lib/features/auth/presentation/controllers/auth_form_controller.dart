import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';

/// Submission state of the login, register and forgot-password forms.
///
/// On success there is nothing to navigate to by hand: the session stream
/// changes and the router redirect moves the user to the app.
class AuthFormController extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitInitial();

  Future<void> signIn({required String email, required String password}) =>
      _submit(
        () =>
            ref.read(signInWithEmailProvider)(email: email, password: password),
      );

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) => _submit(
    () => ref.read(signUpWithEmailProvider)(
      email: email,
      password: password,
      displayName: displayName,
    ),
  );

  Future<void> signInWithGoogle() =>
      _submit(() => ref.read(signInWithGoogleProvider)());

  Future<void> sendReset(String email) =>
      _submit(() => ref.read(sendPasswordResetProvider)(email));

  /// Runs a use case and exposes loading, then success or failure.
  Future<void> _submit<T>(Future<Result<T>> Function() action) async {
    // Ignore a second tap while a request is running.
    if (state is SubmitLoading) return;
    state = const SubmitLoading();
    final result = await action();
    // The page may have been closed during the request.
    if (!ref.mounted) return;
    state = switch (result) {
      Success() => const SubmitSuccess(),
      Err(:final failure) => SubmitFailure(failure),
    };
  }
}

/// `autoDispose`: the state resets when the auth pages are left.
final authFormControllerProvider =
    NotifierProvider.autoDispose<AuthFormController, SubmitState>(
      AuthFormController.new,
    );
