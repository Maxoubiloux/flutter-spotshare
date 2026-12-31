import 'dart:ui';

import 'package:share_plus/share_plus.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/features/social/domain/entities/share_payload.dart';
import 'package:spotshare/features/social/domain/repositories/share_gateway.dart';

/// [ShareGateway] on top of share_plus.
class ShareService implements ShareGateway {
  const ShareService();

  @override
  Future<Result<void>> share(
    SharePayload payload, {
    ShareOrigin? origin,
  }) async {
    try {
      await SharePlus.instance.share(
        // The link is part of the text: share_plus takes a text or a uri,
        // not both.
        ShareParams(
          text: payload.text,
          subject: payload.subject,
          sharePositionOrigin: origin == null
              ? null
              : Rect.fromLTWH(
                  origin.left,
                  origin.top,
                  origin.width,
                  origin.height,
                ),
        ),
      );
      return const Success(null);
    } on Exception catch (error) {
      return Err(UnknownFailure('share', error));
    }
  }
}
