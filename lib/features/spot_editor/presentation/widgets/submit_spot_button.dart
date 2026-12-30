import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_submit_controller.dart';

/// Disabled until the draft is complete, and during the upload.
class SubmitSpotButton extends ConsumerWidget {
  const SubmitSpotButton({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditorControllerProvider(spotId);
    final valid = ref.watch(
      provider.select((draft) => SpotRules.validateDraft(draft) == null),
    );
    final loading = ref.watch(
      spotSubmitControllerProvider.select((state) => state is SubmitLoading),
    );
    final l10n = context.l10n;
    return FilledButton(
      key: const Key('spotEditor.submit'),
      onPressed: valid && !loading
          ? () => ref
                .read(spotSubmitControllerProvider.notifier)
                .submit(ref.read(provider))
          : null,
      child: loading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(spotId == null ? l10n.editorPublish : l10n.editorSaveChanges),
    );
  }
}
