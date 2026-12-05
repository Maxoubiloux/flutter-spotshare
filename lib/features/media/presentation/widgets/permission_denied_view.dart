import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// Explains a refused permission and offers to open the app settings, the
/// only place where a permission refused for good can be granted again.
class PermissionDeniedView extends StatelessWidget {
  const PermissionDeniedView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: spacing.md,
          children: [
            Icon(
              Icons.no_photography_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            Text(message, textAlign: TextAlign.center),
            FilledButton.tonal(
              onPressed: openAppSettings,
              child: Text(context.l10n.mediaOpenSettings),
            ),
          ],
        ),
      ),
    );
  }
}
