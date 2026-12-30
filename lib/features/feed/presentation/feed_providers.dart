import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/feed/presentation/controllers/feed_controller.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// Spots of the feed, live.
///
/// Read straight from the repository: a use case that only forwards the
/// stream would add nothing.
final feedProvider = StreamProvider.autoDispose<List<Spot>>((ref) {
  final query = ref.watch(feedControllerProvider);
  return ref
      .watch(spotRepositoryProvider)
      .watchFeed(limit: query.limit, category: query.category);
});
