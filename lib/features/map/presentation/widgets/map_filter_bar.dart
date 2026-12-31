import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/map/domain/entities/map_filter.dart';
import 'package:spotshare/features/map/presentation/controllers/map_filter_controller.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/widgets/category_chip.dart';

/// Radius and category chips.
class MapFilterBar extends ConsumerWidget {
  const MapFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(mapFilterControllerProvider);
    final controller = ref.read(mapFilterControllerProvider.notifier);
    final gap = context.spacing.sm;
    return Material(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Row(
            children: [
              for (final km in MapFilter.radiusOptions)
                ChoiceChip(
                  label: Text(context.l10n.mapRadius(km.round())),
                  selected: filter.radiusKm == km,
                  onSelected: (_) => controller.setRadius(km),
                ),
            ],
          ),
          _Row(
            children: [
              for (final category in SpotCategory.values)
                FilterChip(
                  label: Text(category.label(context)),
                  selected: filter.category == category,
                  // Tapping the selected chip clears the filter.
                  onSelected: (selected) =>
                      controller.setCategory(selected ? category : null),
                ),
            ],
          ),
          SizedBox(height: gap),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: context.spacing.sm),
    child: Row(spacing: context.spacing.sm, children: children),
  );
}
