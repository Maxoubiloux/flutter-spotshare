import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/gallery_dots.dart';

class SpotGallery extends StatefulWidget {
  const SpotGallery({required this.spot, super.key});

  final Spot spot;

  @override
  State<SpotGallery> createState() => _SpotGalleryState();
}

class _SpotGalleryState extends State<SpotGallery> {
  int _index = 0;
  double _drag = 0;

  @override
  Widget build(BuildContext context) {
    final spot = widget.spot;
    final local = spot.photoUrls.isEmpty;
    final photos = local ? spot.localPhotoPaths : spot.photoUrls;
    if (photos.isEmpty) return const SizedBox.shrink();

    final index = _index.clamp(0, photos.length - 1);
    final l10n = context.l10n;
    return Column(
      children: [
        GestureDetector(
          onTap: () => context.push(Routes.spotGallery(spot.id, index)),
          onHorizontalDragStart: (_) => _drag = 0,
          onHorizontalDragUpdate: (details) => _drag += details.delta.dx,
          onHorizontalDragEnd: (_) {
            if (_drag.abs() < 36) return;
            final next = (index + (_drag < 0 ? 1 : -1)).clamp(
              0,
              photos.length - 1,
            );
            setState(() => _index = next);
          },
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: LayoutBuilder(
              builder: (context, constraints) => SpotImage(
                url: local ? null : photos[index],
                localPath: local ? photos[index] : null,
                width: constraints.maxWidth,
              ),
            ),
          ),
        ),
        if (photos.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: l10n.detailPreviousPhoto,
                onPressed: index > 0
                    ? () => setState(() => _index = index - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: GalleryDots(count: photos.length, index: index),
              ),
              IconButton(
                tooltip: l10n.detailNextPhoto,
                onPressed: index < photos.length - 1
                    ? () => setState(() => _index = index + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          )
        else
          SizedBox(height: context.spacing.sm),
      ],
    );
  }
}
