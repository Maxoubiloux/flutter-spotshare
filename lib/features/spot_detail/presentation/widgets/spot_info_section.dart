import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

class SpotInfoSection extends StatelessWidget {
  const SpotInfoSection({required this.spot, super.key});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).format(spot.createdAt.toLocal());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (spot.address.trim().isNotEmpty)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.place_outlined),
            title: Text(l10n.detailAddress),
            subtitle: Text(spot.address),
          ),
        if (spot.tags.isNotEmpty) ...[
          Text(l10n.detailTags, style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: spacing.sm,
            children: [for (final tag in spot.tags) Chip(label: Text(tag))],
          ),
          SizedBox(height: spacing.sm),
        ],
        if (spot.authorName.trim().isNotEmpty)
          Text(l10n.detailBy(spot.authorName)),
        Text(l10n.detailCreatedOn(date)),
      ],
    );
  }
}
