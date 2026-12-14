import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/app_async_view.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/annotation/presentation/annotation_providers.dart';
import 'package:spotshare/features/annotation/presentation/widgets/annotation_canvas.dart';
import 'package:spotshare/features/annotation/presentation/widgets/annotation_toolbar.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';

/// Full-screen editor to draw on a photo with the finger.
///
/// Opened by the spot editor with `context.push<LocalPhoto>` (no named
/// route): pops the annotated photo, or `null` when the user closes it.
class AnnotationEditorPage extends ConsumerStatefulWidget {
  const AnnotationEditorPage({required this.photoPath, super.key});

  final String photoPath;

  @override
  ConsumerState<AnnotationEditorPage> createState() =>
      _AnnotationEditorPageState();
}

class _AnnotationEditorPageState extends ConsumerState<AnnotationEditorPage> {
  // Kept in the State (not created in build): a GlobalKey must stay the
  // same across rebuilds to keep pointing at the RepaintBoundary.
  final _boundaryKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final image = ref.watch(annotationImageProvider(widget.photoPath));
    return Scaffold(
      appBar: AppBar(
        leading: CloseButton(onPressed: () => Navigator.pop(context)),
        title: Text(context.l10n.annotationTitle),
      ),
      body: SafeArea(
        child: AppAsyncView(
          value: image,
          onRetry: () =>
              ref.invalidate(annotationImageProvider(widget.photoPath)),
          data: (image) => _EditorLayout(
            image: image,
            boundaryKey: _boundaryKey,
            onDone: () => _done(image),
          ),
        ),
      ),
    );
  }

  /// Exports the drawing and closes the editor with the new photo.
  Future<void> _done(ui.Image image) async {
    final navigator = Navigator.of(context);
    // Started BEFORE the dialog opens: the capture of the canvas happens
    // synchronously at the call, then the slow part (PNG, file, JPEG
    // compression) runs while the dialog is shown.
    final pending = ref
        .read(annotationExporterProvider)
        .export(boundaryKey: _boundaryKey, imageWidth: image.width);
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const _ExportingDialog(),
      ),
    );
    final result = await pending;
    if (!mounted) return;
    navigator.pop(); // closes the dialog
    switch (result) {
      case Success(:final value):
        navigator.pop<LocalPhoto>(value);
      case Err(:final failure):
        context.showError(failure.toMessage(context));
    }
  }
}

/// Blocks the editor while the photo is saved.
class _ExportingDialog extends StatelessWidget {
  const _ExportingDialog();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // The back button must not close it: the page closes it itself.
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            SizedBox(width: context.spacing.md),
            Expanded(child: Text(context.l10n.annotationExporting)),
          ],
        ),
      ),
    );
  }
}

/// Photo above the toolbar in portrait, beside it in landscape (phone
/// turned or tablet), so the photo always gets most of the screen.
class _EditorLayout extends StatelessWidget {
  const _EditorLayout({
    required this.image,
    required this.boundaryKey,
    required this.onDone,
  });

  final ui.Image image;
  final GlobalKey boundaryKey;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final landscape = constraints.maxWidth > constraints.maxHeight;
        return Flex(
          direction: landscape ? Axis.horizontal : Axis.vertical,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(context.spacing.sm),
                child: AnnotationCanvas(image: image, boundaryKey: boundaryKey),
              ),
            ),
            SizedBox(
              width: landscape ? 360 : null,
              child: AnnotationToolbar(onDone: onDone),
            ),
          ],
        );
      },
    );
  }
}
