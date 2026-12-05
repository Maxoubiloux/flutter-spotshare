import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/auth/domain/value_objects/credentials.dart';

/// Display name input, validated live with [DisplayName.validate].
class DisplayNameField extends StatelessWidget {
  const DisplayNameField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('auth.displayName'),
      controller: controller,
      decoration: InputDecoration(
        labelText: context.l10n.authDisplayName,
        prefixIcon: const Icon(Icons.person_outline),
      ),
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.nickname],
      textInputAction: TextInputAction.next,
      // Hard limit while typing; the validator explains the rule.
      inputFormatters: [
        LengthLimitingTextInputFormatter(DisplayName.maxLength),
      ],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) =>
          DisplayName.validate(value ?? '')?.toMessage(context),
    );
  }
}
