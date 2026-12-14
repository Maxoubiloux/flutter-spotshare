import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/profile/domain/value_objects/bio.dart';

/// Bio input, validated live with [Bio.validate].
class BioField extends StatelessWidget {
  const BioField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      key: const Key('profile.bio'),
      controller: controller,
      decoration: InputDecoration(
        labelText: l10n.profileBio,
        hintText: l10n.profileBioHint,
        alignLabelWithHint: true,
      ),
      minLines: 2,
      maxLines: 5,
      textCapitalization: TextCapitalization.sentences,
      // Shows the "n/280" counter without blocking the input: the user sees
      // the validation message instead of keys that silently do nothing.
      maxLength: Bio.maxLength,
      maxLengthEnforcement: MaxLengthEnforcement.none,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => Bio.validate(value ?? '')?.toMessage(context),
    );
  }
}
