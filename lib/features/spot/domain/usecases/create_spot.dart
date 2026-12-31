// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/spot/domain/value_objects/spot_rules.dart';

/// Publishes a new spot. An invalid draft never reaches the repository.
class CreateSpot {
  const CreateSpot(this._repository);
  final SpotRepository _repository;

  Future<Result<Spot>> call(SpotDraft draft) async {
    final invalid = SpotRules.validateDraft(draft);
    if (invalid != null) return Err(invalid);
    return _repository.create(draft.copyWith(title: draft.title.trim()));
  }
}
