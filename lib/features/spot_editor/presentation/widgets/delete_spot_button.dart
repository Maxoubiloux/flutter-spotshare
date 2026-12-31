import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_submit_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/confirm_dialog.dart';

/// Deletes the edited spot, after a confirmation.
class DeleteSpotButton extends ConsumerWidget {
  const DeleteSpotButton({required this.spotId, super.key});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    key: const Key('spotEditor.delete'),
    tooltip: context.l10n.editorDelete,
    icon: const Icon(Icons.delete_outline),
    onPressed: () async {
      final controller = ref.read(spotSubmitControllerProvider.notifier);
      if (await confirm(context, context.l10n.editorDeleteConfirm)) {
        await controller.delete(spotId);
      }
    },
  );
}
