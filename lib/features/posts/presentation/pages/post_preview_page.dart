import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/text_direction.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/composer_cubit.dart';
import '../widgets/cut_caption.dart';
import '../widgets/post_bits.dart';
import '../widgets/post_video.dart';

/// How the post will look on each app, full screen.
class PostPreviewPage extends StatefulWidget {
  const PostPreviewPage({
    required this.kind,
    required this.media,
    required this.caption,
    required this.channels,
    super.key,
  });
  final PostKind kind;
  final ComposerMedia media;
  final String caption;

  /// Where it goes. At least one.
  final List<PostChannel> channels;

  static Future<void> open(BuildContext context, PostPreviewPage page) => Navigator.of(context, rootNavigator: true)
      .push<void>(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => page));

  @override
  State<PostPreviewPage> createState() => _PostPreviewPageState();
}

class _PostPreviewPageState extends State<PostPreviewPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<PostChannel> channels = widget.channels;
    final PostChannel channel = channels[_index];
    return Scaffold(
      appBar: RqAppBar(title: l.pubPreview),
      body: SafeArea(
        child: Column(children: <Widget>[
          if (channels.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Row(children: <Widget>[
                for (final (int i, PostChannel c) in channels.indexed)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                    child: RqChip(
                      label: '${c.instagram ? 'Instagram' : 'Facebook'} · ${isolateText(c.name)}',
                      selected: i == _index,
                      onTap: () => setState(() => _index = i),
                    ),
                  ),
              ]),
            ),
          Expanded(
            child: widget.kind == PostKind.post
                ? _Feed(channel: channel, media: widget.media, caption: widget.caption)
                : _FullScreen(
                    channel: channel,
                    media: widget.media,
                    caption: widget.kind == PostKind.story ? '' : widget.caption,
                    story: widget.kind == PostKind.story,
                  ),
          ),
        ]),
      ),
    );
  }
}

/// A post among others: on white or black, as the app of [channel] draws it.
class _Feed extends StatelessWidget {
  const _Feed({required this.channel, required this.media, required this.caption});
  final PostChannel channel;
  final ComposerMedia media;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Widget text = caption.trim().isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: CutCaption(
              caption.trim(),
              // Instagram cuts after two lines, Facebook after five.
              lines: channel.instagram ? 2 : 5,
              more: channel.instagram ? l.pubMore : l.pubSeeMore,
            ));
    final Widget? picture = media is NoMedia ? null : MediaPicture(media, fit: BoxFit.fitWidth);
    final Widget actions = Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(children: <Widget>[
        for (final IconData i in channel.instagram
            ? const <IconData>[Icons.favorite_border_rounded, Icons.mode_comment_outlined, Icons.send_outlined]
            : const <IconData>[Icons.thumb_up_outlined, Icons.mode_comment_outlined, Icons.reply_rounded]) ...<Widget>[
          Icon(i, size: 24),
          const SizedBox(width: AppSpacing.lg),
        ],
      ]),
    );
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(children: <Widget>[
            PageMark(instagram: channel.instagram, size: 32),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(isolateText(channel.name), style: Theme.of(context).textTheme.titleSmall)),
          ]),
        ),
        // Facebook puts the words above the picture, Instagram under it.
        if (!channel.instagram) text,
        if (picture != null) picture,
        actions,
        if (channel.instagram) text,
      ]),
    );
  }
}

/// A Reel or a Story: the whole screen, words over it.
class _FullScreen extends StatelessWidget {
  const _FullScreen({required this.channel, required this.media, required this.caption, required this.story});
  final PostChannel channel;
  final ComposerMedia media;
  final String caption;
  final bool story;

  @override
  Widget build(BuildContext context) {
    const TextStyle white = TextStyle(color: Colors.white, shadows: <Shadow>[Shadow(blurRadius: 8)]);
    final Widget still = MediaPicture(media, fit: BoxFit.contain);
    final String? source = switch (media) {
      // What goes out, or until it is made the whole film.
      VideoMedia(:final VideoFile video, :final String? ready) => ready ?? video.path,
      SavedMedia(:final String url, isVideo: true) => url,
      _ => null,
    };
    final Widget who = Row(children: <Widget>[
      PageMark(instagram: channel.instagram, size: 28),
      const SizedBox(width: AppSpacing.sm),
      Flexible(child: Text(isolateText(channel.name), style: white.copyWith(fontWeight: FontWeight.w700))),
    ]);
    return Center(
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: ColoredBox(
            color: Colors.black,
            child: Stack(fit: StackFit.expand, children: <Widget>[
              if (source == null) still else PostVideo(source: source, still: still),
              PositionedDirectional(
                start: AppSpacing.md,
                end: 64,
                top: story ? AppSpacing.md : null,
                bottom: story ? null : AppSpacing.lg,
                child: IgnorePointer(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    if (story)
                      const Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: LinearProgressIndicator(value: 0.4, minHeight: 2, color: Colors.white),
                      ),
                    who,
                    if (caption.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Text(caption.trim(),
                          textDirection: directionOf(caption),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: white),
                    ],
                  ]),
                ),
              ),
              if (!story)
                const PositionedDirectional(
                  end: AppSpacing.md,
                  bottom: AppSpacing.lg,
                  child: IgnorePointer(
                    child: Column(children: <Widget>[
                      Icon(Icons.favorite_border_rounded, color: Colors.white, size: 28),
                      SizedBox(height: AppSpacing.lg),
                      Icon(Icons.mode_comment_outlined, color: Colors.white, size: 28),
                      SizedBox(height: AppSpacing.lg),
                      Icon(Icons.send_outlined, color: Colors.white, size: 28),
                    ]),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The picture of what was chosen; of a video its cover.
class MediaPicture extends StatelessWidget {
  const MediaPicture(this.media, {required this.fit, super.key});
  final ComposerMedia media;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const Widget none = Center(child: Icon(Icons.movie_outlined, color: Colors.white54, size: 48));
    final ImageProvider? image = switch (media) {
      PictureMedia(:final List<int> jpeg) => MemoryImage(Uint8List.fromList(jpeg)),
      VideoMedia(:final List<int> cover) => MemoryImage(Uint8List.fromList(cover)),
      SavedMedia(:final String? cover, isVideo: true) => cover == null ? null : NetworkImage(cover),
      SavedMedia(:final String url) => NetworkImage(url),
      _ => null,
    };
    if (image == null) return none;
    return Image(image: image, fit: fit, gaplessPlayback: true, errorBuilder: (_, __, ___) => none);
  }
}
