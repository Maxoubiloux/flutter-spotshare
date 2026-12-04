import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

part 'spot_draft.freezed.dart';

/// Content of the creation / edition form, before it becomes a [Spot].
///
/// Every field is optional or defaulted because the form starts empty;
/// `SpotRules.validateDraft` decides when it is complete.
@freezed
abstract class SpotDraft with _$SpotDraft {
  const factory SpotDraft({
    /// `null` = creation; non-null = edition of an existing spot.
    String? id,
    @Default('') String title,
    @Default('') String description,
    @Default(SpotCategory.other) SpotCategory category,
    @Default(<String>[]) List<String> tags,
    @Default('') String address,
    double? lat,
    double? lng,

    /// New photos (local files) to upload.
    @Default(<String>[]) List<String> localPhotoPaths,

    /// Photos already online (edition).
    @Default(<String>[]) List<String> photoUrls,
  }) = _SpotDraft;
}
