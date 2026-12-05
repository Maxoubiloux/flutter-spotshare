import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// "──── or ────" between the email form and the Google button.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: context.spacing.md,
      children: [
        const Expanded(child: Divider()),
        Text(context.l10n.authOr),
        const Expanded(child: Divider()),
      ],
    );
  }
}
