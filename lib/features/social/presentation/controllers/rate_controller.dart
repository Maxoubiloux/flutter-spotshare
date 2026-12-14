import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';

/// Submits the rating of one spot (family argument: the spot id).
///
/// Not optimistic: the sheet waits for the write, then closes. The average
/// on the spot is updated a moment later by the `onRatingWritten` Function
/// and reaches the UI through `spotProvider`.
class RateController extends Notifier<SubmitState> {
  RateController(this.spotId);

  final String spotId;

  @override
  SubmitState build() => const SubmitInitial();

  Future<void> submit({required int value, String? comment}) async {
    // Ignore a double tap while the first write is running.
    if (state is SubmitLoading) return;

    state = const SubmitLoading();
    final result = await ref.read(rateSpotProvider)(
      spotId: spotId,
      value: value,
      comment: comment,
    );
    // The sheet may have been closed meanwhile (autoDispose).
    if (!ref.mounted) return;

    state = switch (result) {
      Success() => SubmitSuccess(spotId),
      Err(:final failure) => SubmitFailure(failure),
    };
  }

  void reset() {
    if (state is SubmitLoading) return;
    state = const SubmitInitial();
  }
}

final rateControllerProvider = NotifierProvider.autoDispose
    .family<RateController, SubmitState, String>(RateController.new);
