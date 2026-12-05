import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// Full-screen preview of a photo before it is kept.
///
/// Pushed with `Navigator.push<bool>`: pops `true` when the user keeps the
/// photo, `false` (or `null` with the back gesture) otherwise.
class PhotoPreviewPage extends StatelessWidget {
  const PhotoPreviewPage({required this.path, super.key});

  final String path;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: CloseButton(onPressed: () => Navigator.pop(context, false)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              // Pinch to zoom on the details before validating.
              child: InteractiveViewer(
                maxScale: 4,
                child: Center(child: Image.file(File(path))),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(context.spacing.md),
              child: FilledButton.icon(
                key: const Key('media.preview.use'),
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.check),
                label: Text(l10n.mediaUsePhoto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
