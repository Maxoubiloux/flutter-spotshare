import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/core/widgets/app_async_view.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_submit_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/confirm_dialog.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/delete_spot_button.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_form.dart';

/// Creation (`spotId == null`) and edition of a spot.
class SpotEditorPage extends ConsumerWidget {
  const SpotEditorPage({this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(spotSubmitControllerProvider, (_, state) {
      switch (state) {
        case SubmitSuccess(:final id):
          if (id == null) {
            context.go(Routes.profile); // Deleted.
          } else {
            context.showInfo(context.l10n.editorPublished);
            if (spotId != null && context.canPop()) {
              context.pop(); // Edition: back to the spot page.
            } else {
              // `replace`: "back" from the spot does not reopen the form.
              context.pushReplacement(Routes.spot(id));
            }
          }
        case SubmitFailure(:final failure):
          context.showError(failure.toMessage(context));
        case SubmitInitial() || SubmitLoading():
          break;
      }
    });
    final id = spotId;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          id == null
              ? context.l10n.editorCreateTitle
              : context.l10n.editorEditTitle,
        ),
        actions: [if (id != null) DeleteSpotButton(spotId: id)],
      ),
      body: SafeArea(
        child: _LeaveGuard(
          spotId: id,
          child: id == null
              ? const SpotEditorForm(spotId: null)
              : _EditForm(spotId: id),
        ),
      ),
    );
  }
}

/// Waits for the spot, so that the fields start with its content.
class _EditForm extends ConsumerWidget {
  const _EditForm({required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppAsyncView(
    value: ref.watch(spotToEditProvider(spotId)),
    onRetry: () => ref.invalidate(spotToEditProvider(spotId)),
    data: (spot) => spot == null
        ? AppEmptyState(message: const NotFoundFailure().toMessage(context))
        : SpotEditorForm(spotId: spotId),
  );
}

/// Asks for confirmation before losing unsaved changes.
class _LeaveGuard extends ConsumerWidget {
  const _LeaveGuard({required this.spotId, required this.child});

  final String? spotId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditorControllerProvider(spotId);
    // Watches the whole draft to know if something changed. `child` is the
    // same instance, so the form below is not rebuilt.
    ref.watch(provider);
    final dirty = ref.read(provider.notifier).isDirty;
    final saved = ref.watch(
      spotSubmitControllerProvider.select((s) => s is SubmitSuccess),
    );
    return PopScope(
      canPop: !dirty || saved,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirm(context, context.l10n.editorDiscardConfirm) &&
            context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: child,
    );
  }
}
