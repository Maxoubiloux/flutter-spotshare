// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';

/// Saves the changes of an existing spot, with the same rules as creation.
class UpdateSpot {
  const UpdateSpot(this._repository);
  final SpotRepository _repository;

  Future<Result<Spot>> call(SpotDraft draft) async {
    if (draft.id == null) return const Err(NotFoundFailure());
    final invalid = SpotRules.validateDraft(draft);
    if (invalid != null) return Err(invalid);
    return _repository.update(draft.copyWith(title: draft.title.trim()));
  }
}
