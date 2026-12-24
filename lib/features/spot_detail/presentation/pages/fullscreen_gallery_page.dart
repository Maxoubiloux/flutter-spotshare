import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:spotshare/features/spot/presentation/hero_tags.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';

class FullscreenGalleryPage extends ConsumerWidget {
  const FullscreenGalleryPage({
    required this.spotId,
    required this.initialIndex,
    this.heroSource = 'feed',
    super.key,
  });

  final String spotId;
  final int initialIndex;
  final String heroSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotProvider(spotId);
    final state = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.detailCloseGallery,
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: switch (state) {
          AsyncData(value: final spot?) => _FullscreenPhotos(
            key: ValueKey((spot.id, initialIndex)),
            photos: spot.photoUrls.isEmpty
                ? spot.localPhotoPaths
                : spot.photoUrls,
            local: spot.photoUrls.isEmpty,
            initialIndex: initialIndex,
            heroTag: spotHeroTag(heroSource, spot.id),
          ),
          AsyncData() => AppEmptyState(message: context.l10n.detailNotFound),
          AsyncError(:final error) || AsyncLoading(:final error?) =>
            AppErrorView(error: error, onRetry: () => ref.invalidate(provider)),
          AsyncLoading() => const AppLoader(),
        },
      ),
    );
  }
}

class _FullscreenPhotos extends StatefulWidget {
  const _FullscreenPhotos({
    required this.photos,
    required this.local,
    required this.initialIndex,
    required this.heroTag,
    super.key,
  });

  final List<String> photos;
  final bool local;
  final int initialIndex;
  final String heroTag;

  @override
  State<_FullscreenPhotos> createState() => _FullscreenPhotosState();
}

class _FullscreenPhotosState extends State<_FullscreenPhotos> {
  late int _index = widget.initialIndex.clamp(
    0,
    widget.photos.isEmpty ? 0 : widget.photos.length - 1,
  );
  late final _pages = PageController(initialPage: _index);
  final _transform = TransformationController();
  bool _zoomed = false;
  final _pointers = <int>{};

  bool get _lockNavigation => _zoomed || _pointers.length > 1;

  void _trackPointer(int pointer, {required bool down}) {
    final wasLocked = _lockNavigation;
    if (down) {
      _pointers.add(pointer);
    } else {
      _pointers.remove(pointer);
    }
    if (wasLocked != _lockNavigation) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onZoomChanged);
  }

  @override
  void dispose() {
    _transform.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _onZoomChanged() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
  }

  void _resetZoom() {
    _transform.value = Matrix4.identity();
  }

  void _goTo(int page) {
    _resetZoom();
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;
    final l10n = context.l10n;
    if (photos.isEmpty) return AppEmptyState(message: l10n.detailNotFound);

    final index = _index.clamp(0, photos.length - 1);
    return Column(
      children: [
        Expanded(
          child: ColoredBox(
            color: Colors.black,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) =>
                  _trackPointer(event.pointer, down: true),
              onPointerUp: (event) => _trackPointer(event.pointer, down: false),
              onPointerCancel: (event) =>
                  _trackPointer(event.pointer, down: false),
              child: LayoutBuilder(
                builder: (context, constraints) => PageView.builder(
                  controller: _pages,
                  physics: _lockNavigation
                      ? const NeverScrollableScrollPhysics()
                      : null,
                  itemCount: photos.length,
                  onPageChanged: (page) {
                    _resetZoom();
                    setState(() => _index = page);
                  },
                  itemBuilder: (context, page) {
                    final image = SpotImage(
                      url: widget.local ? null : photos[page],
                      localPath: widget.local ? photos[page] : null,
                      width: constraints.maxWidth,
                      fit: BoxFit.contain,
                    );
                    if (page != index) return image;
                    return Dismissible(
                      key: ValueKey((page, photos[page])),
                      direction: _lockNavigation
                          ? DismissDirection.none
                          : DismissDirection.down,
                      resizeDuration: null,
                      onDismissed: (_) => context.pop(),
                      child: InteractiveViewer(
                        transformationController: _transform,
                        panEnabled: _zoomed,
                        minScale: 1,
                        maxScale: 4,
                        child: page == 0
                            ? Hero(tag: widget.heroTag, child: image)
                            : image,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        _PhotoControls(
          index: index,
          count: photos.length,
          onPrevious: index > 0 ? () => _goTo(index - 1) : null,
          onNext: index < photos.length - 1 ? () => _goTo(index + 1) : null,
        ),
      ],
    );
  }
}

class _PhotoControls extends StatelessWidget {
  const _PhotoControls({
    required this.index,
    required this.count,
    required this.onPrevious,
    required this.onNext,
  });

  final int index;
  final int count;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: l10n.detailPreviousPhoto,
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Text(l10n.detailPhotoLabel(index + 1, count)),
        IconButton(
          tooltip: l10n.detailNextPhoto,
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
