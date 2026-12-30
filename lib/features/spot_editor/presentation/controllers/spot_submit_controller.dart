import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/state/submit_state.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// Publication, edition and deletion of a spot.
///
/// A [SubmitSuccess] carries the spot id, or `null` after a deletion.
class SpotSubmitController extends Notifier<SubmitState> {
  @override
  SubmitState build() => const SubmitInitial();

  Future<void> submit(SpotDraft draft) async {
    // A double tap must not publish twice.
    if (state is SubmitLoading) return;
    state = const SubmitLoading();
    final Result<Spot> result = draft.id == null
        ? await ref.read(createSpotProvider)(draft)
        : await ref.read(updateSpotProvider)(draft);
    if (!ref.mounted) return;
    state = result.fold((spot) => SubmitSuccess(spot.id), SubmitFailure.new);
  }

  Future<void> delete(String id) async {
    if (state is SubmitLoading) return;
    state = const SubmitLoading();
    final result = await ref.read(deleteSpotProvider)(id);
    if (!ref.mounted) return;
    state = result.fold((_) => const SubmitSuccess(), SubmitFailure.new);
  }
}

final spotSubmitControllerProvider =
    NotifierProvider.autoDispose<SpotSubmitController, SubmitState>(
      SpotSubmitController.new,
    );
