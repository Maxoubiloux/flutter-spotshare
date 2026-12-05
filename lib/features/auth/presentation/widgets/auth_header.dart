import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// App logo and page title, at the top of every auth page.
class AuthHeader extends StatelessWidget {
  const AuthHeader({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      spacing: context.spacing.sm,
      children: [
        Icon(Icons.place_rounded, size: 56, color: theme.colorScheme.primary),
        Text(
          title,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
