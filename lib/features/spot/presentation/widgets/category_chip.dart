import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

/// Display data of a [SpotCategory].
///
/// Lives in presentation (not on the enum) because labels need a
/// [BuildContext] and icons need Flutter: the domain stays pure Dart.
extension SpotCategoryL10n on SpotCategory {
  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      SpotCategory.cafe => l10n.spotCategoryCafe,
      SpotCategory.viewpoint => l10n.spotCategoryViewpoint,
      SpotCategory.streetArt => l10n.spotCategoryStreetArt,
      SpotCategory.restaurant => l10n.spotCategoryRestaurant,
      SpotCategory.park => l10n.spotCategoryPark,
      SpotCategory.other => l10n.spotCategoryOther,
    };
  }

  IconData get icon => switch (this) {
    SpotCategory.cafe => Icons.local_cafe_outlined,
    SpotCategory.viewpoint => Icons.landscape_outlined,
    SpotCategory.streetArt => Icons.palette_outlined,
    SpotCategory.restaurant => Icons.restaurant_outlined,
    SpotCategory.park => Icons.park_outlined,
    SpotCategory.other => Icons.place_outlined,
  };
}

/// Small chip showing a spot category with its icon.
class CategoryChip extends StatelessWidget {
  const CategoryChip({required this.category, super.key});

  final SpotCategory category;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(category.icon, size: 18),
    label: Text(category.label(context)),
    visualDensity: VisualDensity.compact,
  );
}
