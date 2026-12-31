import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';

/// Tags typed one by one. Stateful only for its text controller, which must
/// be emptied once a tag is added.
class TagsInput extends ConsumerStatefulWidget {
  const TagsInput({required this.spotId, super.key});

  final String? spotId;

  @override
  ConsumerState<TagsInput> createState() => _TagsInputState();
}

class _TagsInputState extends ConsumerState<TagsInput> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = spotEditorControllerProvider(widget.spotId);
    final tags = ref.watch(provider.select((draft) => draft.tags));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.spacing.sm,
      children: [
        TextField(
          key: const Key('spotEditor.tags'),
          controller: _text,
          decoration: InputDecoration(
            labelText: context.l10n.editorTags,
            hintText: context.l10n.editorTagsHint,
          ),
          onSubmitted: (value) {
            ref.read(provider.notifier).addTag(value);
            _text.clear();
          },
        ),
        Wrap(
          spacing: context.spacing.sm,
          children: [
            for (final tag in tags)
              InputChip(
                label: Text(tag),
                onDeleted: () => ref.read(provider.notifier).removeTag(tag),
              ),
          ],
        ),
      ],
    );
  }
}
