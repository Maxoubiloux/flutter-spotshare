import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// Horizontal list of the photos of a spot, with a "+" button while fewer
/// than [max] photos are selected.
class PhotoThumbnailStrip extends StatelessWidget {
  const PhotoThumbnailStrip({
    required this.paths,
    required this.onRemove,
    required this.onTap,
    required this.onAdd,
    this.max = 6,
    super.key,
  });

  static const size = 96.0;

  final List<String> paths;
  final void Function(int index) onRemove;
  final void Function(int index) onTap;
  final VoidCallback onAdd;
  final int max;

  @override
  Widget build(BuildContext context) {
    final canAdd = paths.length < max;
    return SizedBox(
      height: size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: paths.length + (canAdd ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(width: context.spacing.sm),
        itemBuilder: (context, index) => index < paths.length
            ? _Thumbnail(
                // Keyed by path: removing a photo does not reuse the
                // decoded image of its neighbour.
                key: ValueKey(paths[index]),
                index: index,
                path: paths[index],
                onTap: () => onTap(index),
                onRemove: () => onRemove(index),
              )
            : _AddButton(onPressed: onAdd),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.index,
    required this.path,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final int index;
  final String path;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            child: Image.file(
              File(path),
              width: PhotoThumbnailStrip.size,
              height: PhotoThumbnailStrip.size,
              fit: BoxFit.cover,
              // Decoded at thumbnail size, not at full resolution.
              cacheWidth: 300,
              errorBuilder: (_, _, _) => const SizedBox.square(
                dimension: PhotoThumbnailStrip.size,
                child: Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: 0,
          end: 0,
          child: IconButton.filledTonal(
            key: Key('media.remove.$index'),
            tooltip: context.l10n.mediaRemovePhoto,
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            color: colors.onSecondaryContainer,
            icon: const Icon(Icons.close),
            onPressed: onRemove,
          ),
        ),
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: PhotoThumbnailStrip.size,
      child: OutlinedButton(
        key: const Key('media.add'),
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Tooltip(
          message: context.l10n.mediaAddPhoto,
          child: const Icon(Icons.add_a_photo_outlined),
        ),
      ),
    );
  }
}
