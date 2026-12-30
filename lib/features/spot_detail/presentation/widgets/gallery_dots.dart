import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';

class GalleryDots extends StatelessWidget {
  const GalleryDots({required this.count, required this.index, super.key});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.detailPhotoLabel(index + 1, count),
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 4,
        children: [
          for (var photo = 0; photo < count; photo++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: photo == index ? 16 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: photo == index
                    ? colors.primary
                    : colors.onSurfaceVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}
