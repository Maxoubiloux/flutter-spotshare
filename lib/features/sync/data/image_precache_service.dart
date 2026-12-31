import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// Downloads the images of the latest spots, to browse the feed offline.
///
/// Same cache as `CachedNetworkImage`, which then finds the files on disk.
class ImagePrecacheService {
  ImagePrecacheService(this._cache);

  static const maxSpots = 10;

  final BaseCacheManager _cache;
  bool _isRunning = false;

  Future<void> precache(List<Spot> spots) async {
    // The feed refreshes often: one download round at a time.
    if (_isRunning) return;
    _isRunning = true;
    try {
      for (final spot in spots.take(maxSpots)) {
        for (final url in {?spot.thumbUrl, ?spot.photoUrls.firstOrNull}) {
          // Does nothing when the file is already in the cache.
          await _cache.getSingleFile(url);
        }
      }
    } on Exception {
      // Only an optimisation: offline or missing image, try next time.
    } finally {
      _isRunning = false;
    }
  }
}
