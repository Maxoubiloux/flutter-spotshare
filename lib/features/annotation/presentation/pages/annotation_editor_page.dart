import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/app_async_view.dart';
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

  Future<void> _done(ui.Image image) async {
    Navigator.pop<LocalPhoto>(context);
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
