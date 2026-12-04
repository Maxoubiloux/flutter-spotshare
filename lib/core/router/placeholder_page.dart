import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';

/// Temporary page for a route whose screen is delivered by a later ticket.
///
/// [title] is the route path: a technical identifier that disappears with
/// the placeholder, not user-facing copy.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(context.l10n.placeholderComingSoon)),
    );
  }
}
