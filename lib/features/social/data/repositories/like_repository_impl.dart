import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/data/datasources/like_remote_data_source.dart';
import 'package:spotshare/features/social/data/mappers/favorite_mapper.dart';
import 'package:spotshare/features/social/domain/entities/favorite_spot.dart';
import 'package:spotshare/features/social/domain/repositories/like_repository.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

class LikeRepositoryImpl implements LikeRepository {
  const LikeRepositoryImpl(this._remote, {required this.clock});

  final LikeRemoteDataSource _remote;

  /// Date of the like, injected to keep tests deterministic.
  final DateTime Function() clock;

  @override
  Stream<bool> watchIsLiked({required String spotId, required String uid}) {
    return _guard(_remote.watchIsLiked(spotId: spotId, uid: uid));
  }

  @override
  Stream<List<FavoriteSpot>> watchFavorites(String uid) {
    return _guard(
      _remote
          .watchFavorites(uid)
          .map((favorites) => favorites.map(favoriteFromDto).toList()),
    );
  }

  @override
  Future<Result<void>> setLiked({
    required Spot spot,
    required String uid,
    required bool liked,
  }) async {
    try {
      if (liked) {
        await _remote.like(
          uid: uid,
          favorite: favoriteDtoFromSpot(spot, clock()),
        );
      } else {
        await _remote.unlike(spotId: spot.id, uid: uid);
      }
      return const Success<void>(null);
    } on FirebaseException catch (error) {
      return Err(_mapFailure(error));
    } catch (error) {
      return Err(UnknownFailure('unknown', error));
    }
  }

  /// Turns the errors of a Firestore stream into domain failures.
  Stream<T> _guard<T>(Stream<T> source) async* {
    try {
      yield* source;
    } on FirebaseException catch (error) {
      throw _mapFailure(error);
    } catch (error) {
      throw UnknownFailure('unknown', error);
    }
  }

  Failure _mapFailure(FirebaseException error) {
    switch (error.code) {
      case 'permission-denied':
        return const PermissionFailure();
      case 'not-found':
        return const NotFoundFailure();
      case 'unavailable':
        return const NetworkFailure();
      default:
        return UnknownFailure(error.code, error);
    }
  }
}
