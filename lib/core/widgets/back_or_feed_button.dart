import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';

/// Back button of a page that a deep link can open directly. There is then
/// no page to go back to: it leads to the feed instead.
class BackOrFeedButton extends StatelessWidget {
  const BackOrFeedButton({super.key});

  @override
  Widget build(BuildContext context) => Navigator.canPop(context)
      ? const BackButton()
      : IconButton(
          tooltip: context.l10n.navFeed,
          onPressed: () => context.go(Routes.feed),
          icon: const Icon(Icons.home_outlined),
        );
}
