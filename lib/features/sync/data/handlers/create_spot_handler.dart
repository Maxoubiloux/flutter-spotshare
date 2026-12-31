import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/core/database/daos/spot_dao.dart';
import 'package:spotshare/core/error/failure_mapper.dart';
import 'package:spotshare/features/media/domain/repositories/media_repository.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_draft_mapper.dart';
import 'package:spotshare/features/sync/data/handlers/op_handler.dart';
import 'package:spotshare/features/sync/data/handlers/spot_photo_uploader.dart';
import 'package:spotshare/features/sync/domain/entities/pending_op.dart';

/// Publishes a spot created on the device, under the same id.
class CreateSpotHandler implements OpHandler {
  const CreateSpotHandler(this._remote, this._local, this._photos, this._media);

  final SpotRemoteDataSource _remote;
  final SpotDao _local;
  final SpotPhotoUploader _photos;
  final MediaRepository _media;

  @override
  Future<void> run(PendingOp op) async {
    final id = op.entityId;
    final draft = spotDraftFromJson(id, op.payload);

    var online = await _remote.fetchById(id).timeout(networkTimeout);
    // Already there when an earlier try stopped right after the write.
    if (online == null) {
      // Photos first: a published spot never points to a missing photo.
      final photos = await _photos.upload(
        uid: op.uid,
        spotId: id,
        opId: op.id,
        paths: draft.localPhotoPaths,
      );
      await writeOnce(
        exists: () async => await _remote.fetchById(id) != null,
        write: () => _remote.create(id, {
          ...spotFieldsFromDraft(
            draft,
            photoUrls: photos.urls,
            thumbUrl: photos.thumbUrl,
          ),
          'authorId': op.uid,
          'authorName': op.payload['authorName'],
          'videoUrl': null,
          // Counters start at zero; only Cloud Functions change them later.
          'ratingAvg': 0,
          'ratingCount': 0,
          'likesCount': 0,
          'commentsCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      );
      online = await _remote.fetchById(id).timeout(networkTimeout);
    }

    await _local.markSynced(
      id,
      photoUrls: online?.photoUrls ?? const [],
      thumbUrl: online?.thumbUrl,
    );
    // Last: until then the screens still show the local files.
    for (final path in draft.localPhotoPaths) {
      await _media.deleteLocal(path);
    }
  }
}
