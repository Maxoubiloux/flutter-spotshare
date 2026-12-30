import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/feed/presentation/controllers/feed_controller.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

void main() {
  test('loadMore adds a page only when the current one is full', () {
    final container = ProviderContainer.test();
    final controller = container.read(feedControllerProvider.notifier)
      ..loadMore(loaded: 4);
    expect(container.read(feedControllerProvider).limit, 10);

    controller.loadMore(loaded: 10);
    expect(container.read(feedControllerProvider).limit, 20);
  });

  test('setCategory resets the limit', () {
    final container = ProviderContainer.test();
    container.read(feedControllerProvider.notifier)
      ..loadMore(loaded: 10)
      ..setCategory(SpotCategory.cafe);

    expect(
      container.read(feedControllerProvider),
      const FeedQuery(category: SpotCategory.cafe),
    );
  });
}
