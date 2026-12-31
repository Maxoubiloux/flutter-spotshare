import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/window_size.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/category_selector.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/location_section.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/photos_section.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_text_fields.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/submit_spot_button.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/tags_input.dart';

/// Layout of the form: one column on phones, two on large screens.
class SpotEditorForm extends StatelessWidget {
  const SpotEditorForm({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context) {
    final gap = context.spacing.md;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        TitleField(spotId: spotId),
        DescriptionField(spotId: spotId),
        CategorySelector(spotId: spotId),
        TagsInput(spotId: spotId),
      ],
    );
    final media = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        PhotosSection(spotId: spotId),
        LocationSection(spotId: spotId),
      ],
    );
    final wide = context.windowSize == WindowSize.expanded;

    // Not a ListView: a field scrolled away must keep its text.
    return Form(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: gap,
                children: [
                  Expanded(child: texts),
                  Expanded(child: media),
                ],
              )
            else ...[
              texts,
              media,
            ],
            SubmitSpotButton(spotId: spotId),
          ],
        ),
      ),
    );
  }
}
