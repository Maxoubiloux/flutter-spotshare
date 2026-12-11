import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/repositories/comment_repository_impl.dart';
import 'package:spotshare/features/social/domain/entities/comment.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';
import 'package:spotshare/features/social/domain/usecases/add_comment.dart';

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => CommentRepositoryImpl(
    CommentRemoteDataSource(ref.watch(firestoreProvider)),
  ),
);

final addCommentProvider = Provider<AddComment>((ref) {
  final uuid = ref.watch(uuidProvider);
  return AddComment(
    ref.watch(commentRepositoryProvider),
    newId: () => uuid.v4(),
    clock: ref.watch(clockProvider),
  );
});

final commentsProvider = StreamProvider.autoDispose
    .family<List<Comment>, String>(
      (ref, spotId) =>
          ref.watch(commentRepositoryProvider).watchComments(spotId),
    );
