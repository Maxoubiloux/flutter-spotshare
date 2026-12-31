import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';
import 'package:spotshare/core/widgets/app_loader.dart';

/// Renders an [AsyncValue] and animates the switch between its states.
///
/// ```dart
/// AppAsyncView(
///   value: ref.watch(spotProvider(id)),
///   data: (spot) => SpotDetails(spot: spot),
///   onRetry: () => ref.invalidate(spotProvider(id)),
/// )
/// ```
class AppAsyncView<T> extends StatelessWidget {
  const AppAsyncView({
    required this.value,
    required this.data,
    this.onRetry,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    // Each state gets its own ValueKey: AnimatedSwitcher only animates when
    // the key or the type of its child changes, so the key guarantees a
    // cross-fade between states even if two of them used the same widget type.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      // Exhaustive switch: AsyncValue is sealed, the compiler checks that
      // loading, data and error are all handled.
      child: switch (value) {
        AsyncData(:final value) => KeyedSubtree(
          key: const ValueKey('data'),
          child: data(value),
        ),
        // Riverpod retries a failed provider by itself: meanwhile the state
        // is `AsyncLoading` with the last error, which must stay visible.
        AsyncError(:final error) || AsyncLoading(:final error?) => AppErrorView(
          key: const ValueKey('error'),
          error: error,
          onRetry: onRetry,
        ),
        AsyncLoading() => const AppLoader(key: ValueKey('loading')),
      },
    );
  }
}
