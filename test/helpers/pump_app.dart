import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 exposes `Override` from misc.dart.
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [widget] inside a [ProviderScope] and a [MaterialApp].
///
/// Theme and localizations are added in F02.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget, {List<Override> overrides = const []}) {
    return pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(home: widget),
      ),
    );
  }
}
