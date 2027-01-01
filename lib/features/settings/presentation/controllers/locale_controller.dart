import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/settings/presentation/settings_providers.dart';

/// Language of the app, watched by `MaterialApp`. `null` = device language.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() =>
      _toLocale(ref.watch(settingsRepositoryProvider).readLocale());

  /// [languageCode] is `'fr'`, `'en'` or `null`. Applied at once, saved
  /// right after.
  Future<void> set(String? languageCode) {
    state = _toLocale(languageCode);
    return ref.read(changeLocaleProvider)(languageCode);
  }

  static Locale? _toLocale(String? code) => code == null ? null : Locale(code);
}

/// Not `autoDispose`: the language lives as long as the app.
final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
