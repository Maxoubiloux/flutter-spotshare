import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';

/// Formats an average with one decimal, in the app language ("4,5" / "4.5").
String formatRating(BuildContext context, double value) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: 1,
  ).format(value);
}

/// Five read-only stars showing [value] (0 to 5), rounded to the nearest
/// half star. Use `StarPicker` to let the user choose a rating.
class RatingStars extends StatelessWidget {
  const RatingStars({required this.value, this.size = 20, super.key});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    // 3.7 -> 3.5, 3.8 -> 4.0: only full and half stars are drawn.
    final rounded = (value * 2).round() / 2;

    return Semantics(
      // One label for the 5 icons instead of 5 unnamed images.
      label: context.l10n.ratingAverage(formatRating(context, value)),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var star = 1; star <= 5; star++)
            Icon(_iconFor(star, rounded), size: size, color: color),
        ],
      ),
    );
  }

  static IconData _iconFor(int star, double rounded) {
    if (rounded >= star) return Icons.star;
    if (rounded >= star - 0.5) return Icons.star_half;
    return Icons.star_border;
  }
}
