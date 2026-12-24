import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';

class FullscreenGalleryPage extends ConsumerWidget {
  const FullscreenGalleryPage({
    required this.spotId,
    required this.initialIndex,
    super.key,
  });

  final String spotId;
  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotProvider(spotId);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.detailCloseGallery,
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: switch (ref.watch(provider)) {
          AsyncData(value: final spot?) => _FullscreenPhotos(
            key: ValueKey(spot.id),
            spot: spot,
            initialIndex: initialIndex,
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
    required this.spot,
    required this.initialIndex,
    super.key,
  });

  final Spot spot;
  final int initialIndex;

  @override
  State<_FullscreenPhotos> createState() => _FullscreenPhotosState();
}

class _FullscreenPhotosState extends State<_FullscreenPhotos> {
  late int _index = widget.initialIndex;
  double _scale = 1;
  double _startScale = 1;
  Offset _drag = Offset.zero;
  bool _isPinching = false;

  void _startGesture(ScaleStartDetails details) {
    _startScale = _scale;
    _drag = Offset.zero;
    _isPinching = details.pointerCount > 1;
  }

  void _updateGesture(ScaleUpdateDetails details) {
    if (details.pointerCount > 1) {
      _isPinching = true;
      setState(() => _scale = (_startScale * details.scale).clamp(1.0, 4.0));
    } else if (!_isPinching && _scale == 1) {
      _drag += details.focalPointDelta;
    }
  }

  void _endGesture(ScaleEndDetails details, int index, int count) {
    if (details.pointerCount != 0 || _isPinching || _scale != 1) return;

    if (_drag.dy > 80 && _drag.dy > _drag.dx.abs()) {
      context.pop();
    } else if (_drag.dx.abs() > 56 && _drag.dx.abs() > _drag.dy.abs()) {
      final next = (index + (_drag.dx < 0 ? 1 : -1)).clamp(0, count - 1);
      if (next != index) _selectPhoto(next);
    }
  }

  void _selectPhoto(int index) {
    setState(() {
      _index = index;
      _scale = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final spot = widget.spot;
    final local = spot.photoUrls.isEmpty;
    final photos = local ? spot.localPhotoPaths : spot.photoUrls;
    final l10n = context.l10n;
    if (photos.isEmpty) return AppEmptyState(message: l10n.detailNotFound);

    final index = _index.clamp(0, photos.length - 1);
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => GestureDetector(
              onScaleStart: _startGesture,
              onScaleUpdate: _updateGesture,
              onScaleEnd: (details) =>
                  _endGesture(details, index, photos.length),
              child: ColoredBox(
                color: Colors.black,
                child: ClipRect(
                  child: SizedBox.expand(
                    child: Transform.scale(
                      scale: _scale,
                      child: SpotImage(
                        url: local ? null : photos[index],
                        localPath: local ? photos[index] : null,
                        width: constraints.maxWidth,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: l10n.detailPreviousPhoto,
                onPressed: index > 0 ? () => _selectPhoto(index - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text(l10n.detailPhotoLabel(index + 1, photos.length)),
              IconButton(
                tooltip: l10n.detailNextPhoto,
                onPressed: index < photos.length - 1
                    ? () => _selectPhoto(index + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
