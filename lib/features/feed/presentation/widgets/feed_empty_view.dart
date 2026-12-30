import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/router/routes.dart';
import 'package:spotshare/core/theme/app_spacing.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';

class FeedEmptyView extends StatelessWidget {
  const FeedEmptyView({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: context.spacing.md,
    children: [
      Flexible(child: AppEmptyState(message: context.l10n.feedEmpty)),
      FilledButton.tonal(
        onPressed: () => context.push(Routes.spotNew),
        child: Text(context.l10n.feedAddSpot),
      ),
    ],
  );
}
