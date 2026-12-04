import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';
import 'package:spotshare/features/auth/presentation/auth_failure_listener.dart';
import 'package:spotshare/features/auth/presentation/controllers/auth_form_controller.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_header.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_or_divider.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_page_layout.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_submit_button.dart';
import 'package:spotshare/features/auth/presentation/widgets/display_name_field.dart';
import 'package:spotshare/features/auth/presentation/widgets/email_field.dart';
import 'package:spotshare/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:spotshare/features/auth/presentation/widgets/password_field.dart';

/// Account creation with a display name, an email and a password.
///
/// Like sign-in, success needs no navigation: the new session makes the
/// router leave the auth pages.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _displayName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _isValid =>
      DisplayName.validate(_displayName.text) == null &&
      Email.validate(_email.text) == null &&
      Password.validate(_password.text) == null;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(authFormControllerProvider.notifier)
        .signUp(
          email: _email.text,
          password: _password.text,
          displayName: _displayName.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listenAuthFailures(context);
    final l10n = context.l10n;
    return AuthPageLayout(
      children: [
        AuthHeader(title: l10n.authSignUpTitle),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              spacing: context.spacing.md,
              children: [
                DisplayNameField(controller: _displayName),
                EmailField(controller: _email),
                PasswordField(
                  controller: _password,
                  isNewPassword: true,
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_displayName, _email, _password]),
          builder: (context, _) => AuthSubmitButton(
            label: l10n.authSignUp,
            onPressed: _isValid ? _submit : null,
          ),
        ),
        const AuthOrDivider(),
        const GoogleSignInButton(),
      ],
    );
  }
}
