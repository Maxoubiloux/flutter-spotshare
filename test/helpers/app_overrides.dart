import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/core/deeplink/deep_link_listener.dart';
import 'package:spotshare/core/di/core_providers.dart';

/// Overrides needed to pump the real `SpotShareApp`: everything it starts
/// that relies on a native plugin.
Future<List<Override>> appOverrides({
  Map<String, Object> preferences = const {},
  Stream<Uri> links = const Stream.empty(),
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  final prefs = await SharedPreferences.getInstance();
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    incomingLinksProvider.overrideWithValue(links),
  ];
}
