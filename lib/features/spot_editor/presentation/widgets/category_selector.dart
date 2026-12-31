import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';

/// One choice chip per category.
class CategorySelector extends ConsumerWidget {
  const CategorySelector({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotEditorControllerProvider(spotId);
    final selected = ref.watch(provider.select((draft) => draft.category));
    return Wrap(
      spacing: context.spacing.sm,
      children: [
        for (final category in SpotCategory.values)
          ChoiceChip(
            avatar: Icon(category.icon, size: 18),
            label: Text(category.label(context)),
            selected: category == selected,
            onSelected: (_) =>
                ref.read(provider.notifier).setCategory(category),
          ),
      ],
    );
  }
}
