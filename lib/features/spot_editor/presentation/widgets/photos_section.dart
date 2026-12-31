import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/annotation/presentation/pages/annotation_editor_page.dart';
import 'package:spotshare/features/media/domain/entities/local_photo.dart';
import 'package:spotshare/features/media/presentation/widgets/photo_source_sheet.dart';
import 'package:spotshare/features/media/presentation/widgets/photo_thumbnail_strip.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';

/// Photos of the spot: those already online, then the new ones, which can be
/// drawn on before being published.
class PhotosSection extends ConsumerWidget {
  const PhotosSection({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditorControllerProvider(spotId);
    final paths = ref.watch(provider.select((d) => d.localPhotoPaths));
    final urls = ref.watch(provider.select((d) => d.photoUrls));
    final controller = ref.read(provider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: context.spacing.sm,
      children: [
        Text(
          context.l10n.editorPhotos,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (urls.isNotEmpty)
          _OnlinePhotos(urls: urls, onRemove: controller.removeOnlinePhoto),
        PhotoThumbnailStrip(
          paths: paths,
          max: SpotRules.photosMax - urls.length,
          onAdd: () => _add(context, controller),
          onTap: (index) => _annotate(context, controller, index, paths[index]),
          onRemove: controller.removePhoto,
        ),
        Text(
          context.l10n.editorAnnotateHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Future<void> _add(
    BuildContext context,
    SpotEditorController controller,
  ) async {
    final source = await PhotoSourceSheet.show(context);
    if (source == null) return;
    final failure = await controller.pickPhoto(source);
    if (failure != null && context.mounted) {
      context.showError(failure.toMessage(context));
    }
  }

  Future<void> _annotate(
    BuildContext context,
    SpotEditorController controller,
    int index,
    String path,
  ) async {
    final annotated = await Navigator.of(context).push<LocalPhoto>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AnnotationEditorPage(photoPath: path),
      ),
    );
    if (annotated != null) controller.replacePhoto(index, annotated.path);
  }
}

/// Photos already published (edition): they can only be removed.
class _OnlinePhotos extends StatelessWidget {
  const _OnlinePhotos({required this.urls, required this.onRemove});

  final List<String> urls;
  final void Function(String url) onRemove;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: context.spacing.sm,
    runSpacing: context.spacing.sm,
    children: [
      for (final url in urls)
        SizedBox.square(
          dimension: PhotoThumbnailStrip.size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SpotImage(url: url, width: PhotoThumbnailStrip.size),
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: IconButton.filledTonal(
                  tooltip: context.l10n.mediaRemovePhoto,
                  visualDensity: VisualDensity.compact,
                  iconSize: 18,
                  icon: const Icon(Icons.close),
                  onPressed: () => onRemove(url),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
