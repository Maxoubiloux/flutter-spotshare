import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/like_state.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// Like state of one spot, with an optimistic [toggle].
///
/// The state combines two Firestore sources: the user's like document
/// ([isLikedProvider]) and the spot's `likesCount` ([spotProvider]), which
/// a Cloud Function updates a moment after the like is written.
class SpotLikeController extends Notifier<LikeState> {
  SpotLikeController(this.spotId);

  final String spotId;

  // Last values received from Firestore.
  bool _serverLiked = false;
  int _serverCount = 0;

  /// Own likes (+1) and unlikes (-1) saved but not counted yet by the
  /// Function. Without it the counter would go back for a moment
  /// (11 → 10 → 11) between the write and the Function update.
  int _uncounted = 0;

  /// Toggles still waiting for Firestore: meanwhile the optimistic state is
  /// shown and server events only update the fields above.
  int _pending = 0;

  @override
  LikeState build() {
    // `listen` and not `watch`: a `watch` would recreate this notifier on
    // each server event and lose the fields above.
    final liked = ref.listen(isLikedProvider(spotId), (_, next) {
      _serverLiked = next.value ?? _serverLiked;
      _showServerState();
    });
    final count = ref.listen(
      spotProvider(spotId).select((spot) => spot.value?.likesCount ?? 0),
      (_, next) {
        _serverCount = next;
        // The counter moved: the Function has counted our last change.
        _uncounted = 0;
        _showServerState();
      },
    );
    _serverLiked = liked.read().value ?? false;
    _serverCount = count.read();
    return _serverState;
  }

  LikeState get _serverState =>
      LikeState(liked: _serverLiked, count: max(0, _serverCount + _uncounted));

  void _showServerState() {
    if (_pending == 0) state = _serverState;
  }

  /// Likes or unlikes the spot. The UI changes at once; it goes back to
  /// the previous state if the write fails, and the failure is returned so
  /// that the widget can show it.
  Future<Failure?> toggle() async {
    // Not loaded yet, or deleted: nothing to like.
    final spot = ref.read(spotProvider(spotId)).value;
    if (spot == null) return null;

    final previous = state;
    final next = previous.toggled();
    state = next; // Optimistic: no wait for the network.
    _pending++;

    final result = await ref.read(toggleLikeProvider)(
      spot: spot,
      liked: next.liked,
    );
    // The button may have left the screen during the request.
    if (!ref.mounted) return null;
    _pending--;

    switch (result) {
      case Success():
        _serverLiked = next.liked;
        _uncounted += next.liked ? 1 : -1;
        _showServerState();
        return null;
      case Err(:final failure):
        _serverLiked = previous.liked; // Rollback.
        _showServerState();
        return failure;
    }
  }
}

final spotLikeControllerProvider = NotifierProvider.autoDispose
    .family<SpotLikeController, LikeState, String>(SpotLikeController.new);
