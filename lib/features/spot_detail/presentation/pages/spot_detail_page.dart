import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/widgets/app_empty_state.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:spotshare/core/widgets/back_or_feed_button.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot_detail/presentation/widgets/spot_detail_view.dart';

class SpotDetailPage extends ConsumerWidget {
  const SpotDetailPage({
    required this.spotId,
    this.heroSource = 'feed',
    super.key,
  });

  final String spotId;
  final String heroSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = spotProvider(spotId);
    final spot = ref.watch(provider);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [
          for (final child in previous)
            IgnorePointer(
              key: child.key,
              child: HeroMode(enabled: false, child: child),
            ),
          ?current,
        ],
      ),
      child: switch (spot) {
        AsyncData(value: final value?) => SpotDetailView(
          key: ValueKey('spot:${value.id}'),
          spot: value,
          heroSource: heroSource,
        ),
        AsyncData() => _SpotDetailMessage(
          key: const ValueKey('missing'),
          child: AppEmptyState(message: context.l10n.detailNotFound),
        ),
        AsyncError(:final error) ||
        AsyncLoading(:final error?) => _SpotDetailMessage(
          key: const ValueKey('error'),
          child: AppErrorView(
            error: error,
            onRetry: () => ref.invalidate(provider),
          ),
        ),
        AsyncLoading() => const _SpotDetailMessage(
          key: ValueKey('loading'),
          child: AppLoader(),
        ),
      },
    );
  }
}

class _SpotDetailMessage extends StatelessWidget {
  const _SpotDetailMessage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const BackOrFeedButton(),
      title: Text(context.l10n.detailTitle),
    ),
    body: SafeArea(child: child),
  );
}
