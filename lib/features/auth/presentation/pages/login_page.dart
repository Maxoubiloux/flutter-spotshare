import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';
import 'package:spotshare/features/auth/presentation/auth_failure_listener.dart';
import 'package:spotshare/features/auth/presentation/controllers/auth_form_controller.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_header.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_or_divider.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_page_layout.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_submit_button.dart';
import 'package:spotshare/features/auth/presentation/widgets/email_field.dart';
import 'package:spotshare/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:spotshare/features/auth/presentation/widgets/password_field.dart';

/// Email / password sign-in.
///
/// After a successful sign-in there is no `context.go`: the session changes
/// and the router redirect opens the feed (or the deep link in `?from=`).
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  // The form key and text controllers live in the State (not in Riverpod):
  // they are tied to the widgets of this page.
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Same rules as the use case: the button is enabled only when they pass.
  bool get _isValid =>
      Email.validate(_email.text) == null &&
      Password.validate(_password.text) == null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(authFormControllerProvider.notifier)
        .signIn(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    ref.listenAuthFailures(context);
    final l10n = context.l10n;
    return AuthPageLayout(
      children: [
        AuthHeader(title: l10n.authSignInTitle),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              spacing: context.spacing.md,
              children: [
                EmailField(controller: _email),
                PasswordField(
                  controller: _password,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => context.push(Routes.forgotPassword),
            child: Text(l10n.authForgotPassword),
          ),
        ),
        // Rebuilds only the button when a field changes, to enable it.
        ListenableBuilder(
          listenable: Listenable.merge([_email, _password]),
          builder: (context, _) => AuthSubmitButton(
            label: l10n.authSignIn,
            onPressed: _isValid ? _submit : null,
          ),
        ),
        const AuthOrDivider(),
        const GoogleSignInButton(),
        const _SignUpLink(),
      ],
    );
  }
}

/// "No account yet? Sign up" link to the register page.
class _SignUpLink extends StatelessWidget {
  const _SignUpLink();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.authNoAccount),
        TextButton(
          onPressed: () => context.push(Routes.register),
          child: Text(l10n.authSignUp),
        ),
      ],
    );
  }
}
