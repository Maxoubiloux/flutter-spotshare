import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

/// Email input, validated live with the domain rule [Email.validate].
class EmailField extends StatelessWidget {
  const EmailField({
    required this.controller,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('auth.email'),
      controller: controller,
      decoration: InputDecoration(
        labelText: context.l10n.authEmail,
        prefixIcon: const Icon(Icons.alternate_email),
      ),
      keyboardType: TextInputType.emailAddress,
      autocorrect: false,
      autofillHints: const [AutofillHints.email],
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      // Errors appear as soon as the user has typed in the field.
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => Email.validate(value ?? '')?.toMessage(context),
    );
  }
}
