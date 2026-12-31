import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/result.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/social/domain/entities/share_payload.dart';
import 'package:spotshare/features/social/presentation/social_providers.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';

/// `overlay`: on a photo (feed), white icon with a shadow.
/// `standard`: on a surface (spot page), themed icon.
enum ShareButtonStyle { overlay, standard }

/// Opens the native share sheet with a link to the spot.
class ShareButton extends ConsumerWidget {
  const ShareButton({
    required this.spotId,
    this.style = ShareButtonStyle.standard,
    super.key,
  });

  final String spotId;
  final ShareButtonStyle style;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final spot = ref.read(spotProvider(spotId)).value;
    if (spot == null) return;
    final l10n = context.l10n;
    final result = await ref.read(shareSpotProvider)(
      spot,
      subject: l10n.shareSubject,
      message: (spot, uri) => l10n.shareMessage(spot.title, uri.toString()),
      origin: _originOf(context),
    );
    if (result case Err(:final failure) when context.mounted) {
      context.showError(failure.toMessage(context));
    }
  }

  /// [context] is the one of this button: its box is the anchor on iPad.
  static ShareOrigin? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox) return null;
    final corner = box.localToGlobal(Offset.zero);
    return (
      left: corner.dx,
      top: corner.dy,
      width: box.size.width,
      height: box.size.height,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Disabled until the spot is on the server: the link would be dead.
    final canShare = ref.watch(
      spotProvider(spotId)
          .select((spot) => spot.value != null && !spot.value!.isPendingSync),
    );
    final overlay = style == ShareButtonStyle.overlay;
    return IconButton(
      key: Key('share.$spotId'),
      tooltip: context.l10n.shareAction,
      onPressed: canShare ? () => _share(context, ref) : null,
      icon: Icon(
        Icons.share_outlined,
        color: overlay && canShare ? Colors.white : null,
        // Keeps the white icon readable on light photos.
        shadows: overlay
            ? const [Shadow(blurRadius: 8, color: Colors.black54)]
            : null,
      ),
    );
  }
}
