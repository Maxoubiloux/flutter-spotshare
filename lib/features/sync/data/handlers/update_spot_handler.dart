import 'package:spotshare/core/database/daos/spot_dao.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_draft_mapper.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';
import 'package:spotshare/features/sync/data/handlers/spot_photo_uploader.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Sends the edition of a spot. Sending it twice writes the same values.
class UpdateSpotHandler implements OpHandler {
  const UpdateSpotHandler(this._remote, this._local, this._photos, this._media);

  final SpotRemoteDataSource _remote;
  final SpotDao _local;
  final SpotPhotoUploader _photos;
  final MediaRepository _media;

  @override
  Future<void> run(PendingOp op) async {
    final id = op.entityId;
    final draft = spotDraftFromJson(id, op.payload);
    final online = await _remote.fetchById(id).timeout(networkTimeout);
    // Deleted meanwhile, from another device.
    if (online == null) throw const NotFoundFailure();

    // An earlier try stopped after the write: its photos are already in the
    // spot, and the local files may be gone.
    if (online.photoUrls.any((url) => url.contains(op.id))) {
      return _local.markSynced(
        id,
        photoUrls: online.photoUrls,
        thumbUrl: online.thumbUrl,
      );
    }

    final added = draft.localPhotoPaths.isEmpty
        ? null
        : await _photos.upload(
            uid: op.uid,
            spotId: id,
            opId: op.id,
            paths: draft.localPhotoPaths,
          );
    // Kept photos first, then the new ones.
    final urls = [...draft.photoUrls, ...?added?.urls];
    final kept = draft.photoUrls.firstOrNull;
    final String? thumbUrl;
    if (kept == null) {
      thumbUrl = added?.thumbUrl;
    } else {
      // Same cover photo: its thumbnail is still the right one.
      thumbUrl = kept == online.photoUrls.firstOrNull ? online.thumbUrl : kept;
    }

    await _remote
        .update(
          id,
          spotFieldsFromDraft(draft, photoUrls: urls, thumbUrl: thumbUrl),
        )
        .timeout(networkTimeout);
    await _local.markSynced(id, photoUrls: urls, thumbUrl: thumbUrl);
    for (final path in draft.localPhotoPaths) {
      await _media.deleteLocal(path);
    }
  }
}
