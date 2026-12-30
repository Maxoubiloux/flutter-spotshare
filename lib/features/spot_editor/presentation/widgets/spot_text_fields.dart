import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_field_validators.dart';

/// Title, validated while typing.
class TitleField extends ConsumerWidget {
  const TitleField({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditorControllerProvider(spotId);
    return TextFormField(
      key: const Key('spotEditor.title'),
      // `read`: the field owns its text once created.
      initialValue: ref.read(provider).title,
      maxLength: SpotRules.titleMax,
      textInputAction: TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => validateSpotTitle(context, value),
      decoration: InputDecoration(labelText: context.l10n.editorTitle),
      onChanged: ref.read(provider.notifier).setTitle,
    );
  }
}

class DescriptionField extends ConsumerWidget {
  const DescriptionField({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditorControllerProvider(spotId);
    return TextFormField(
      key: const Key('spotEditor.description'),
      initialValue: ref.read(provider).description,
      maxLength: SpotRules.descriptionMax,
      minLines: 3,
      maxLines: 8,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) => validateSpotDescription(context, value),
      decoration: InputDecoration(labelText: context.l10n.editorDescription),
      onChanged: ref.read(provider.notifier).setDescription,
    );
  }
}
