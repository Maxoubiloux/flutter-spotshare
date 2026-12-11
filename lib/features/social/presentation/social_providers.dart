import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/features/social/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/social/data/repositories/comment_repository_impl.dart';
import 'package:spotshare/features/social/domain/repositories/comment_repository.dart';

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => CommentRepositoryImpl(
    CommentRemoteDataSource(ref.watch(firestoreProvider)),
  ),
);
