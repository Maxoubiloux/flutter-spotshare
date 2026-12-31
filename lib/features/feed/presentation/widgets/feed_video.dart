import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n_extension.dart';
import 'package:spotshare/core/widgets/app_loader.dart';
import 'package:video_player/video_player.dart';

/// Muted looping video. The player exists only while the page is visible, so
/// a single video is decoded at a time.
class FeedVideo extends StatefulWidget {
  const FeedVideo({required this.url, required this.isActive, super.key});

  final String url;
  final bool isActive;

  @override
  State<FeedVideo> createState() => _FeedVideoState();
}

class _FeedVideoState extends State<FeedVideo> {
  VideoPlayerController? _player;

  // Called on first build and when the tab is hidden or shown again
  // (TickerMode is off in a hidden tab).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(FeedVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    unawaited(_player?.dispose());
    super.dispose();
  }

  void _sync() {
    final shouldPlay = widget.isActive && TickerMode.valuesOf(context).enabled;
    if (!shouldPlay) {
      unawaited(_player?.dispose());
      _player = null;
    } else if (_player == null) {
      unawaited(_start());
    }
  }

  Future<void> _start() async {
    final player = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _player = player;
    try {
      await player.initialize();
      await player.setLooping(true);
      await player.setVolume(0);
      // The page may have been left during the download.
      if (!mounted || _player != player) return;
      await player.play();
      setState(() {});
    } on Exception {
      // Offline or unreadable: the loader stays.
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    if (player == null || !player.value.isInitialized) return const AppLoader();
    return Semantics(
      label: context.l10n.feedVideoLabel,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox.fromSize(
          size: player.value.size,
          child: VideoPlayer(player),
        ),
      ),
    );
  }
}
