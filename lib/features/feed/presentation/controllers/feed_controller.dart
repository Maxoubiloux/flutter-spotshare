import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

part 'feed_controller.freezed.dart';

/// What the feed asks to the repository.
@freezed
abstract class FeedQuery with _$FeedQuery {
  const factory FeedQuery({
    @Default(FeedController.pageSize) int limit,
    SpotCategory? category,
  }) = _FeedQuery;
}

/// Pagination and category filter of the feed. Not `autoDispose`: the filter
/// is kept when the user leaves the tab.
class FeedController extends Notifier<FeedQuery> {
  static const pageSize = 10;

  @override
  FeedQuery build() => const FeedQuery();

  /// Asks for one more page. [loaded] is the number of spots on screen: when
  /// it is below the limit there is nothing more to ask for.
  void loadMore({required int loaded}) {
    if (loaded < state.limit) return;
    state = state.copyWith(limit: state.limit + pageSize);
  }

  void setCategory(SpotCategory? category) =>
      state = FeedQuery(category: category);
}

final feedControllerProvider = NotifierProvider<FeedController, FeedQuery>(
  FeedController.new,
);
