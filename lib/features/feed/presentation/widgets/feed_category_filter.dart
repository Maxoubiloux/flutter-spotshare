import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/feed/presentation/controllers/feed_controller.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';

/// Horizontal chips: all categories, or one.
class FeedCategoryFilter extends ConsumerWidget {
  const FeedCategoryFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      feedControllerProvider.select((query) => query.category),
    );
    final controller = ref.read(feedControllerProvider.notifier);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.all(context.spacing.sm),
      child: Row(
        spacing: context.spacing.sm,
        children: [
          FilterChip(
            label: Text(context.l10n.feedAllCategories),
            selected: selected == null,
            onSelected: (_) => controller.setCategory(null),
          ),
          for (final category in SpotCategory.values)
            FilterChip(
              label: Text(category.label(context)),
              selected: selected == category,
              onSelected: (_) => controller.setCategory(category),
            ),
        ],
      ),
    );
  }
}
