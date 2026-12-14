import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/features/annotation/presentation/controllers/annotation_controller.dart';
import 'package:spotshare/features/annotation/presentation/widgets/color_dot.dart';

/// Tools of the editor: colours, stroke width, history and validation.
///
/// Each section watches only the part of the state it shows (`select`):
/// drawing a stroke does not rebuild the palette nor the slider.
class AnnotationToolbar extends StatelessWidget {
  const AnnotationToolbar({required this.onDone, super.key});

  /// Exports the annotated photo.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    // Scrollable: in landscape on a small phone the toolbar sits beside
    // the photo and may be taller than the screen.
    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _ColorPalette(),
          const _WidthSlider(),
          _ActionsRow(onDone: onDone),
        ],
      ),
    );
  }
}

class _ColorPalette extends ConsumerWidget {
  const _ColorPalette();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    // The default stroke colour (AnnotationState.colorValue) comes first,
    // then 3 colours of the theme, then white and black.
    final palette = [
      (const Color(0xFFE53935), l10n.annotationColorRed),
      (colors.primary, l10n.annotationColorPrimary),
      (colors.secondary, l10n.annotationColorSecondary),
      (colors.tertiary, l10n.annotationColorTertiary),
      (Colors.white, l10n.annotationColorWhite),
      (Colors.black, l10n.annotationColorBlack),
    ];
    final selected = ref.watch(
      annotationControllerProvider.select((s) => s.colorValue),
    );
    final controller = ref.read(annotationControllerProvider.notifier);
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final (color, name) in palette)
          ColorDot(
            key: Key('annotation.color.${color.toARGB32()}'),
            color: color,
            label: l10n.annotationColor(name),
            selected: color.toARGB32() == selected,
            onTap: () => controller.setColor(color.toARGB32()),
          ),
      ],
    );
  }
}

class _WidthSlider extends ConsumerWidget {
  const _WidthSlider();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final width = ref.watch(
      annotationControllerProvider.select((s) => s.width),
    );
    return Row(
      children: [
        const Icon(Icons.line_weight),
        Expanded(
          child: Slider(
            value: width,
            min: 2,
            max: 20,
            divisions: 18,
            label: width.round().toString(),
            semanticFormatterCallback: (v) =>
                '${l10n.annotationWidth} ${v.round()}',
            onChanged: ref.read(annotationControllerProvider.notifier).setWidth,
          ),
        ),
      ],
    );
  }
}

class _ActionsRow extends ConsumerWidget {
  const _ActionsRow({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // A record: one rebuild only when one of the two booleans changes.
    final (canUndo, canRedo) = ref.watch(
      annotationControllerProvider.select((s) => (s.canUndo, s.canRedo)),
    );
    final controller = ref.read(annotationControllerProvider.notifier);
    return Row(
      children: [
        IconButton(
          tooltip: l10n.annotationUndo,
          onPressed: canUndo ? controller.undo : null,
          icon: const Icon(Icons.undo),
        ),
        IconButton(
          tooltip: l10n.annotationRedo,
          onPressed: canRedo ? controller.redo : null,
          icon: const Icon(Icons.redo),
        ),
        IconButton(
          tooltip: l10n.annotationClear,
          // Clearing removes the redo stack too: enabled if either has
          // something to remove.
          onPressed: canUndo || canRedo ? controller.clear : null,
          icon: const Icon(Icons.delete_sweep_outlined),
        ),
        const Spacer(),
        FilledButton.icon(
          key: const Key('annotation.done'),
          onPressed: onDone,
          icon: const Icon(Icons.check),
          label: Text(l10n.annotationDone),
        ),
      ],
    );
  }
}
