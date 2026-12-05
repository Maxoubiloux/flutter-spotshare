import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_spacing.dart';

/// Common frame of the auth pages: scrollable, centered, and limited to
/// [maxWidth] so that the form stays readable on a tablet.
class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({required this.children, super.key});

  static const maxWidth = 480.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Scaffold(
      // Empty app bar: shows the back arrow when the page was pushed.
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(spacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: spacing.md,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
