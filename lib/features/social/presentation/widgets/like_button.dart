import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/widgets/snackbars.dart';
import 'package:spotshare/features/social/presentation/controllers/spot_like_controller.dart';

/// `overlay`: on a photo (feed), white icon with a shadow, count below.
/// `standard`: on a surface (spot page), themed icon, count on the side.
enum LikeButtonStyle { overlay, standard }

// Keeps the white icon and count readable on light photos.
const _overlayShadows = [Shadow(blurRadius: 8, color: Colors.black54)];

/// Heart that likes / unlikes a spot, with its likes count.
///
/// The only widget that watches the like state: a tap rebuilds this button
/// and nothing else (not the feed card nor the spot page around it).
class LikeButton extends ConsumerWidget {
  const LikeButton({
    required this.spotId,
    this.style = LikeButtonStyle.standard,
    super.key,
  });

  final String spotId;
  final LikeButtonStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final like = ref.watch(spotLikeControllerProvider(spotId));
    final l10n = context.l10n;
    final overlay = style == LikeButtonStyle.overlay;

    Future<void> onPressed() async {
      unawaited(HapticFeedback.lightImpact());
      final failure = await ref
          .read(spotLikeControllerProvider(spotId).notifier)
          .toggle();
      // The state is already rolled back: only tell the user.
      if (failure != null && context.mounted) {
        context.showError(l10n.likeError);
      }
    }

    final button = IconButton(
      key: Key('like.$spotId'),
      tooltip: like.liked ? l10n.likeRemove : l10n.likeAdd,
      onPressed: onPressed,
      icon: _LikeIcon(liked: like.liked, overlay: overlay),
    );
    final count = _LikeCount(count: like.count, overlay: overlay);

    return overlay
        ? Column(mainAxisSize: MainAxisSize.min, children: [button, count])
        : Row(mainAxisSize: MainAxisSize.min, children: [button, count]);
  }
}

/// Filled or empty heart; the change is animated with a scale.
class _LikeIcon extends StatelessWidget {
  const _LikeIcon({required this.liked, required this.overlay});

  final bool liked;
  final bool overlay;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final Color color;
    if (liked) {
      // Red in both themes: the usual colour of a "liked" heart.
      color = colors.error;
    } else {
      color = overlay ? Colors.white : colors.onSurfaceVariant;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        liked ? Icons.favorite : Icons.favorite_border,
        // A new key makes AnimatedSwitcher animate the icon change.
        key: ValueKey(liked),
        color: color,
        shadows: overlay ? _overlayShadows : null,
      ),
    );
  }
}

class _LikeCount extends StatelessWidget {
  const _LikeCount({required this.count, required this.overlay});

  final int count;
  final bool overlay;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (overlay) {
      // Number only: there is little room under the icon in the feed.
      return Text(
        '$count',
        style: textTheme.labelMedium?.copyWith(
          color: Colors.white,
          shadows: _overlayShadows,
        ),
      );
    }
    return Text(context.l10n.likeCount(count), style: textTheme.labelLarge);
  }
}
