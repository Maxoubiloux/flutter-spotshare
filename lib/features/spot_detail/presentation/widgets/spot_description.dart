import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';

class SpotDescription extends StatefulWidget {
  const SpotDescription({required this.description, super.key});

  final String description;

  @override
  State<SpotDescription> createState() => _SpotDescriptionState();
}

class _SpotDescriptionState extends State<SpotDescription> {
  static const _previewLength = 180;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final description = widget.description.trim();
    final hasPreview = description.length > _previewLength;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          alignment: Alignment.topLeft,
          child: Text(
            description,
            maxLines: hasPreview && !_expanded ? 3 : null,
            overflow: hasPreview && !_expanded ? TextOverflow.ellipsis : null,
          ),
        ),
        if (hasPreview)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? l10n.detailSeeLess : l10n.detailSeeMore),
          ),
      ],
    );
  }
}
