import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';

/// Bottom sheet asking where the new photo comes from.
class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({super.key});

  /// The chosen source, or `null` if the sheet was dismissed.
  static Future<PhotoSource?> show(BuildContext context) =>
      showModalBottomSheet<PhotoSource>(
        context: context,
        showDragHandle: true,
        builder: (_) => const PhotoSourceSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: const Key('media.source.camera'),
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.mediaCamera),
            onTap: () => Navigator.pop(context, PhotoSource.camera),
          ),
          ListTile(
            key: const Key('media.source.gallery'),
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.mediaGallery),
            onTap: () => Navigator.pop(context, PhotoSource.gallery),
          ),
        ],
      ),
    );
  }
}
