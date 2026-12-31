import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/data/repositories/fake_spot_repository.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/controllers/spot_editor_controller.dart';

import '../../../../helpers/fixtures.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer.test(
      overrides: [
        spotRepositoryProvider.overrideWithValue(FakeSpotRepository()),
      ],
    );
  });

  test('loads the existing spot in edition', () async {
    final provider = spotEditorControllerProvider(fakeSpot.id);
    container.listen(provider, (_, _) {});
    await container.read(spotToEditProvider(fakeSpot.id).future);

    expect(container.read(provider).title, fakeSpot.title);
    expect(container.read(provider.notifier).isDirty, isFalse);
  });

  test('addTag ignores duplicates and respects the maximum', () {
    final provider = spotEditorControllerProvider(null);
    container.listen(provider, (_, _) {});
    final controller = container.read(provider.notifier)
      ..addTag('Coffee')
      ..addTag('coffee ')
      ..addTag('');
    expect(container.read(provider).tags, ['coffee']);

    for (var i = 0; i < 20; i++) {
      controller.addTag('t$i');
    }
    expect(container.read(provider).tags, hasLength(10));
  });
}
