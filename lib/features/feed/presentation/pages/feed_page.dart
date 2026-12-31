import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:spotshare/features/feed/presentation/controllers/feed_controller.dart';
import 'package:spotshare/features/feed/presentation/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_category_filter.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_empty_view.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_pager.dart';

/// Home screen: full-screen spots, swiped vertically.
class FeedPage extends ConsumerWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider);
    final category = ref.watch(
      feedControllerProvider.select((query) => query.category),
    );
    return Scaffold(
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (feed) {
              // Any known value first: while the next page loads, the pager
              // stays on screen and keeps its position.
              AsyncValue(:final value?) =>
                value.isEmpty
                    ? const FeedEmptyView()
                    : FeedPager(key: ValueKey(category), spots: value),
              AsyncError(:final error) => AppErrorView(
                error: error,
                onRetry: () => ref.invalidate(feedProvider),
              ),
              _ => const AppLoader(),
            },
          ),
          const Align(
            alignment: Alignment.topCenter,
            child: FeedCategoryFilter(),
          ),
        ],
      ),
    );
  }
}
