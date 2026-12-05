import 'package:freezed_annotation/freezed_annotation.dart';

part 'address_suggestion.freezed.dart';

/// One result of an address search: what to show, and where it is.
@freezed
abstract class AddressSuggestion with _$AddressSuggestion {
  const factory AddressSuggestion({
    required String label,
    required double lat,
    required double lng,
  }) = _AddressSuggestion;
}
