import 'package:material_ui/material_ui.dart';

/// Material 3 window size classes, by available width in dp.
enum WindowSize {
  /// Phone in portrait: < 600 dp.
  compact,

  /// Small tablet or phone in landscape: 600–840 dp.
  medium,

  /// Large tablet: > 840 dp.
  expanded;

  static WindowSize fromWidth(double width) {
    if (width < 600) return WindowSize.compact;
    if (width < 840) return WindowSize.medium;
    return WindowSize.expanded;
  }
}

extension WindowSizeX on BuildContext {
  /// Window size class of the current screen.
  ///
  /// `MediaQuery.sizeOf` only rebuilds the widget when the size changes,
  /// whereas `MediaQuery.of(context).size` would also rebuild it on every
  /// inset change (keyboard opening, status bar...).
  WindowSize get windowSize =>
      WindowSize.fromWidth(MediaQuery.sizeOf(this).width);
}
