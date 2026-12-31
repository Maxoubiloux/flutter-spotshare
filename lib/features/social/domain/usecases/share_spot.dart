// Pure Dart: usable from the domain layer.
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/share_payload.dart';
import 'package:spotshare/features/social/domain/repositories/share_gateway.dart';
import 'package:spotshare/features/social/domain/usecases/build_share_payload.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// Opens the native share sheet with the link of a spot.
class ShareSpot {
  const ShareSpot(this._gateway, this._buildPayload);

  final ShareGateway _gateway;
  final BuildSharePayload _buildPayload;

  Future<Result<void>> call(
    Spot spot, {
    required String subject,
    required String Function(Spot spot, Uri uri) message,
    ShareOrigin? origin,
  }) async {
    // Not on the server yet: nobody else could open the link.
    if (spot.isPendingSync) return const Err(NotFoundFailure());
    return _gateway.share(
      _buildPayload(spot, subject: subject, message: message),
      origin: origin,
    );
  }
}
