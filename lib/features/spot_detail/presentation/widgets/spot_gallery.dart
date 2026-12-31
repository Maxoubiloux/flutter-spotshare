import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/hero_tags.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/gallery_dots.dart';

class SpotGallery extends StatefulWidget {
  const SpotGallery({required this.spot, required this.heroSource, super.key});

  final Spot spot;
  final String heroSource;

  @override
  State<SpotGallery> createState() => _SpotGalleryState();
}

class _SpotGalleryState extends State<SpotGallery> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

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
        Flexible(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: LayoutBuilder(
              builder: (context, constraints) => PageView.builder(
                controller: _pages,
                itemCount: photos.length,
                onPageChanged: (page) => setState(() => _index = page),
                itemBuilder: (context, page) {
                  final image = SpotImage(
                    url: local ? null : photos[page],
                    localPath: local ? photos[page] : null,
                    width: constraints.maxWidth,
                  );
                  return Semantics(
                    button: true,
                    label: l10n.detailPhotoLabel(page + 1, photos.length),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(
                        Routes.spotGallery(spot.id, page),
                        extra: widget.heroSource,
                      ),
                      child: page == 0 && index == 0
                          ? Hero(
                              tag: spotHeroTag(widget.heroSource, spot.id),
                              child: image,
                            )
                          : image,
                    ),
                  );
                },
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
                onPressed: index > 0 ? () => _goTo(index - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: GalleryDots(count: photos.length, index: index),
              ),
              IconButton(
                tooltip: l10n.detailNextPhoto,
                onPressed: index < photos.length - 1
                    ? () => _goTo(index + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}
