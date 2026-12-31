import 'package:spotshare/core/database/daos/spot_dao.dart';

/// Removes from the device the spots not refreshed for a month.
class CachePurgeService {
  const CachePurgeService(
    this._spots, {
    required this.favoriteIds,
    required this.clock,
  });

  static const maxAge = Duration(days: 30);

  final SpotDao _spots;
  final Future<Set<String>> Function() favoriteIds;
  final DateTime Function() clock;

  /// Favourites and spots waiting for sync are always kept.
  Future<void> purge() async {
    final Set<String> keep;
    try {
      keep = await favoriteIds();
    } on Exception {
      // Favourites unknown: removing one by mistake is worse than waiting
      // for the next start.
      return;
    }
    await _spots.purgeOlderThan(clock().subtract(maxAge), keepIds: keep);
  }
}
