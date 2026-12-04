import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// `SharedPreferences.getInstance()` is asynchronous, but providers that read
/// preferences should stay synchronous. So the instance is awaited once in
/// `main()` and injected with `overrideWithValue`. Throwing here makes a
/// missing override fail loudly instead of silently.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);

final uuidProvider = Provider<Uuid>((ref) => const Uuid());

/// Current time source, overridable in tests to get deterministic dates.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
