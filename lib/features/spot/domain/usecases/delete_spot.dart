// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

/// Deletes a spot. The Firestore rules only allow its author to do it.
class DeleteSpot {
  const DeleteSpot(this._repository);
  final SpotRepository _repository;

  Future<Result<void>> call(String id) => _repository.delete(id);
}
