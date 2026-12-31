// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/share_payload.dart';

/// Native share sheet, behind an interface so that tests can replace it.
abstract interface class ShareGateway {
  /// A sheet closed by the user is a [Success]: nothing went wrong.
  Future<Result<void>> share(SharePayload payload, {ShareOrigin? origin});
}
