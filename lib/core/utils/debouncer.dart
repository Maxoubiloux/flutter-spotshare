// Pure Dart: usable from the domain layer.
import 'dart:async';

/// Runs an action only after [delay] has passed without a new call.
///
/// Typical use: address search, where we query only once the user stops
/// typing instead of on every keystroke.
class Debouncer {
  Debouncer(this.delay);

  final Duration delay;
  Timer? _timer;

  /// Schedules [action], cancelling any action still waiting.
  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Cancels the pending action. Call it from the owner's `dispose`.
  void dispose() => _timer?.cancel();
}
