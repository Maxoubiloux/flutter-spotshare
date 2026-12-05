import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';
import 'package:spotshare/features/auth/presentation/auth_failure_listener.dart';
import 'package:spotshare/features/auth/presentation/controllers/auth_form_controller.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_header.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_page_layout.dart';
import 'package:spotshare/features/auth/presentation/widgets/auth_submit_button.dart';
import 'package:spotshare/features/auth/presentation/widgets/email_field.dart';

/// Sends a password reset email, then goes back to the login page.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authFormControllerProvider.notifier).sendReset(_email.text);
  }

  /// Confirms the sending and leaves the page. Unlike sign-in, the session
  /// does not change here, so the page navigates by itself.
  void _onSent() {
    context.showInfo(context.l10n.authResetSent);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listenAuthFailures(context)
      ..listen(authFormControllerProvider, (_, next) {
        if (next is SubmitSuccess) _onSent();
      });
    final l10n = context.l10n;
    return AuthPageLayout(
      children: [
        AuthHeader(title: l10n.authForgotPasswordTitle),
        Text(l10n.authResetHint, textAlign: TextAlign.center),
        Form(
          key: _formKey,
          child: EmailField(
            controller: _email,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
        ListenableBuilder(
          listenable: _email,
          builder: (context, _) => AuthSubmitButton(
            label: l10n.authSendReset,
            onPressed: Email.validate(_email.text) == null ? _submit : null,
          ),
        ),
      ],
    );
  }
}
