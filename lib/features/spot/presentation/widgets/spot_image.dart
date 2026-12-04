import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// A spot photo: a local file (captured offline, not uploaded yet) or a
/// cached network image.
///
/// [width] is the displayed width: the image is decoded at that size times
/// the pixel ratio (`memCacheWidth`) instead of its full 1080 px, which
/// saves a lot of memory in the feed.
class SpotImage extends StatelessWidget {
  const SpotImage({
    required this.url,
    required this.width,
    this.localPath,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String? url;
  final String? localPath;
  final double width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final cacheWidth = (width * MediaQuery.devicePixelRatioOf(context)).round();
    final path = localPath;
    if (path != null) {
      return Image.file(
        File(path),
        width: width,
        fit: fit,
        cacheWidth: cacheWidth,
        errorBuilder: (_, _, _) => const _ImageError(),
      );
    }
    final url = this.url;
    if (url == null) return const _ImagePlaceholder();
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      fit: fit,
      memCacheWidth: cacheWidth,
      placeholder: (_, _) => const _ImagePlaceholder(),
      errorWidget: (_, _, _) => const _ImageError(),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: const SizedBox.expand(),
  );
}

class _ImageError extends StatelessWidget {
  const _ImageError();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
