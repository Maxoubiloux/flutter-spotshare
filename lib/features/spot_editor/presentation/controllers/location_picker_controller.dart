import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/utils/debouncer.dart';
import 'package:spotshare/features/location/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/location/presentation/location_providers.dart';

/// Address suggestions while the user types, and "use my position".
class LocationPickerController extends AsyncNotifier<List<AddressSuggestion>> {
  final _debouncer = Debouncer(const Duration(milliseconds: 300));

  @override
  Future<List<AddressSuggestion>> build() async {
    ref.onDispose(_debouncer.dispose);
    return const [];
  }

  /// Queries only once the user stops typing: every request is billed.
  void search(String query, {required String lang}) {
    _debouncer.run(() async {
      state = const AsyncLoading();
      final result = await ref.read(searchAddressProvider)(query, lang: lang);
      if (!ref.mounted) return;
      state = result.fold(
        AsyncData.new,
        (failure) => AsyncError(failure, StackTrace.current),
      );
    });
  }

  void clear() {
    _debouncer.dispose();
    state = const AsyncData([]);
  }

  /// GPS position with its readable address. If only the address lookup
  /// fails, the coordinates are used as a label: the position is still good.
  Future<Result<AddressSuggestion>> useCurrentPosition({
    required String lang,
  }) async {
    final position = await ref.read(getCurrentPositionProvider)();
    switch (position) {
      case Err(:final failure):
        return Err(failure);
      case Success(:final value):
        final address = await ref.read(reverseGeocodeProvider)(
          value,
          lang: lang,
        );
        final label = address.fold(
          (text) => text,
          (_) =>
              '${value.lat.toStringAsFixed(5)}, ${value.lng.toStringAsFixed(5)}',
        );
        return Success(
          AddressSuggestion(label: label, lat: value.lat, lng: value.lng),
        );
    }
  }
}

final locationPickerControllerProvider =
    AsyncNotifierProvider.autoDispose<
      LocationPickerController,
      List<AddressSuggestion>
    >(LocationPickerController.new);
