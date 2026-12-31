import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// Responsive grid shared by the two dashboard tabs.
class DashboardGrid extends StatelessWidget {
  const DashboardGrid({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// About 180 dp per tile: 2 columns on a phone, up to 6 on a tablet.
  static int columnsFor(double width) => (width / 180).floor().clamp(2, 6);

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        // The extra space keeps the last row above the floating button.
        padding: EdgeInsets.all(spacing.md).copyWith(bottom: 88),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columnsFor(constraints.maxWidth),
          mainAxisSpacing: spacing.sm,
          crossAxisSpacing: spacing.sm,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}
