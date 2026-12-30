import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// Plays a video of the phone or the server over and over, with [still] until
/// it runs. A tap stops it.
class PostVideo extends StatefulWidget {
  const PostVideo({required this.source, required this.still, super.key});

  /// A path on this phone or an https address.
  final String source;
  final Widget still;

  @override
  State<PostVideo> createState() => _PostVideoState();
}

class _PostVideoState extends State<PostVideo> {
  late final VideoPlayerController _player = widget.source.startsWith('https://')
      ? VideoPlayerController.networkUrl(Uri.parse(widget.source))
      : VideoPlayerController.file(File(widget.source));
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      await _player.initialize();
      await _player.setLooping(true);
      if (!mounted) return;
      setState(() => _ready = true);
      await _player.play();
    } catch (_) {
      // The still picture stays.
    }
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return widget.still;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.pubPlay,
      child: GestureDetector(
        onTap: () => _player.value.isPlaying ? _player.pause() : _player.play(),
        child: Stack(alignment: Alignment.center, fit: StackFit.expand, children: <Widget>[
          FittedBox(
            fit: BoxFit.contain,
            child: SizedBox.fromSize(size: _player.value.size, child: VideoPlayer(_player)),
          ),
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _player,
            builder: (BuildContext context, VideoPlayerValue v, _) => AnimatedOpacity(
              opacity: v.isPlaying ? 0 : 1,
              duration: RqMotion.of(context, RqMotion.fast),
              child: const Icon(Icons.play_circle_fill_rounded, size: 64, color: Colors.white),
            ),
          ),
        ]),
      ),
    );
  }
}
