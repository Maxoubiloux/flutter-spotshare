import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_image.dart';

class SpotGallery extends StatelessWidget {
  const SpotGallery({required this.spot, super.key});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final local = spot.photoUrls.isEmpty;
    final photos = local ? spot.localPhotoPaths : spot.photoUrls;
    final spacing = context.spacing;
    if (photos.isEmpty) return const SizedBox.shrink();

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final photo = photos[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: index == photos.length - 1 ? 0 : spacing.sm,
                ),
                child: SizedBox(
                  width: width,
                  child: SpotImage(
                    url: local ? null : photo,
                    localPath: local ? photo : null,
                    width: width,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
