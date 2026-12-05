import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

/// Password input with a show / hide button, validated live with the
/// domain rule [Password.validate].
///
/// Stateful only for [_obscured], a purely visual leaf state: `setState`
/// is allowed here (business state goes through Riverpod).
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    this.isNewPassword = false,
    this.textInputAction = TextInputAction.done,
    this.onFieldSubmitted,
    super.key,
  });

  final TextEditingController controller;

  /// `true` on the register page: lets the OS suggest a strong password.
  final bool isNewPassword;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      key: const Key('auth.password'),
      controller: widget.controller,
      obscureText: _obscured,
      decoration: InputDecoration(
        labelText: l10n.authPassword,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _obscured ? l10n.authShowPassword : l10n.authHidePassword,
          icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      ),
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [
        if (widget.isNewPassword)
          AutofillHints.newPassword
        else
          AutofillHints.password,
      ],
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => Password.validate(value ?? '')?.toMessage(context),
    );
  }
}
