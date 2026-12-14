import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';

/// Five tappable stars to choose a rating from 1 to 5.
///
/// [value] is the selected rating (0 = none yet). [onChanged] is `null`
/// when the picker is disabled (e.g. while saving).
class StarPicker extends StatelessWidget {
  const StarPicker({required this.value, required this.onChanged, super.key});

  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final onChanged = this.onChanged;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var star = 1; star <= 5; star++)
          // One accessibility node per star: "4 étoiles, bouton, sélectionné".
          MergeSemantics(
            child: Semantics(
              // Explicit label: a tooltip is read as a hint, not a name.
              label: l10n.ratingStarLabel(star),
              selected: star <= value,
              child: IconButton(
                key: Key('star.$star'),
                // IconButton already gives a 48 x 48 dp touch target.
                iconSize: 36,
                isSelected: star <= value,
                onPressed: onChanged == null ? null : () => onChanged(star),
                icon: Icon(Icons.star_border, color: colors.onSurfaceVariant),
                selectedIcon: Icon(Icons.star, color: colors.primary),
              ),
            ),
          ),
      ],
    );
  }
}
