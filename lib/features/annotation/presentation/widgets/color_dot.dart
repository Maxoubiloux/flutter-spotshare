import 'package:material_ui/material_ui.dart';

/// A round colour swatch of the palette, ringed when selected.
class ColorDot extends StatelessWidget {
  const ColorDot({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Color color;

  /// Read by screen readers, e.g. "Couleur rouge".
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      // 48 x 48: minimum touch target recommended by Material.
      child: SizedBox.square(
        dimension: 48,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                // Thin outline so that white stays visible on a light theme
                // (and black on a dark one); thick ring when selected.
                border: Border.all(
                  color: selected ? colors.primary : colors.outline,
                  width: selected ? 3 : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
