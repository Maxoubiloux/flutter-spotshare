// Pure Dart: usable from the domain layer.
import 'package:spotshare/features/social/domain/entities/share_payload.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

/// Builds the link and the text shared for a spot.
class BuildSharePayload {
  const BuildSharePayload({required this.host});

  /// Domain of the links (`DEEP_LINK_HOST`).
  final String host;

  /// [message] is given by the UI, which knows the user's language.
  SharePayload call(
    Spot spot, {
    required String subject,
    required String Function(Spot spot, Uri uri) message,
  }) {
    final uri = Uri.https(host, '/spot/${spot.id}');
    return SharePayload(text: message(spot, uri), subject: subject, uri: uri);
  }
}
