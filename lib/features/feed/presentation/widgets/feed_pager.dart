import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/feed/presentation/controllers/feed_controller.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_card.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// Vertical pages. Stateful because it owns the [PageController] and the
/// index of the visible page (only that one plays its video).
class FeedPager extends ConsumerStatefulWidget {
  const FeedPager({required this.spots, super.key});

  final List<Spot> spots;

  @override
  ConsumerState<FeedPager> createState() => _FeedPagerState();
}

class _FeedPagerState extends ConsumerState<FeedPager> {
  final _pages = PageController();
  int _current = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _current = index);
    final spots = widget.spots;
    // Next page asked before the user reaches the end.
    if (index >= spots.length - 3) {
      ref.read(feedControllerProvider.notifier).loadMore(loaded: spots.length);
    }
    // The next photo is downloaded before the swipe.
    if (index + 1 < spots.length) {
      final url = spots[index + 1].photoUrls.firstOrNull;
      if (url != null) {
        precacheImage(CachedNetworkImageProvider(url), context);
      }
    }
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    controller: _pages,
    scrollDirection: Axis.vertical,
    onPageChanged: _onPageChanged,
    itemCount: widget.spots.length,
    itemBuilder: (context, index) => FeedCard(
      key: ValueKey(widget.spots[index].id),
      spot: widget.spots[index],
      isActive: index == _current,
    ),
  );
}
