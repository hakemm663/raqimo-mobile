import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/composer_cubit.dart';
import '../pages/post_preview_page.dart';
import 'post_text.dart';

/// The picture or video of the post: choose it, see how far it is, pick its cover.
class ComposerMediaBox extends StatelessWidget {
  const ComposerMediaBox({
    required this.state,
    required this.onPick,
    required this.onRemove,
    required this.onAgain,
    required this.onCover,
    super.key,
  });
  final ComposerState state;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final VoidCallback onAgain;
  final ValueChanged<double> onCover;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ComposerMedia m = state.media;
    final bool idle = state.sending == null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      if (state.opening)
        Semantics(
          liveRegion: true,
          child: Column(children: <Widget>[
            const RqSkeleton(height: 180, radius: AppRadius.card),
            const SizedBox(height: AppSpacing.sm),
            Text(l.pubGetting, style: Theme.of(context).textTheme.bodySmall),
          ]),
        )
      else if (m is NoMedia)
        RqButton.secondary(
          label: switch (state.kind) {
            PostKind.post => l.pubPickPicture,
            PostKind.reel => l.pubPickVideo,
            PostKind.story => l.pubPickMedia,
          },
          icon: state.kind == PostKind.reel ? Icons.movie_outlined : Icons.add_photo_alternate_outlined,
          onPressed: idle ? onPick : null,
        )
      else ...<Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: ColoredBox(
                color: Colors.black,
                child: state.hasVideo
                    ? AspectRatio(aspectRatio: 9 / 16, child: MediaPicture(m, fit: BoxFit.contain))
                    : MediaPicture(m, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        if (m is VideoMedia) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          _Step(m.step, onAgain: idle ? onAgain : null),
          const SizedBox(height: AppSpacing.md),
          Text(l.pubCover, style: Theme.of(context).textTheme.titleSmall),
          Text(l.pubCoverHint, style: Theme.of(context).textTheme.bodySmall),
          Slider.adaptive(
            value: m.coverAt.clamp(0, m.video.seconds),
            max: m.video.seconds,
            semanticFormatterCallback: (double v) => formatNumber(v.round()),
            onChanged: idle ? onCover : null,
          ),
        ],
        Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
          Flexible(child: RqButton.ghost(label: l.pubChange, onPressed: idle ? onPick : null)),
          Flexible(child: RqButton.ghost(label: l.pubRemoveMedia, onPressed: idle ? onRemove : null)),
        ]),
      ],
      if (state.refusal != null) RqInlineError(videoRefusalText(l, state.refusal!)),
      if (state.video case final VideoFile v when !v.isTall && state.kind != PostKind.post)
        Text(l.pubNotTall,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.warning.ink(context))),
    ]);
  }
}

class _Step extends StatelessWidget {
  const _Step(this.step, {required this.onAgain});
  final VideoStep step;
  final VoidCallback? onAgain;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    Widget going(double part, String Function(String) text) =>
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          LinearProgressIndicator(
            value: part,
            minHeight: 6,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: AppColors.brandBlue,
            backgroundColor: AppColors.brandBlue.withValues(alpha: 0.15),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(text(formatPercent((part * 100).round())), style: Theme.of(context).textTheme.bodySmall),
        ]);
    return switch (step) {
      VideoShrinking(:final double part) => going(part, l.pubShrinking),
      VideoUploading(:final double part) => going(part, l.pubUploading),
      VideoUploaded() => Row(children: <Widget>[
          Icon(Icons.check_circle_outline_rounded, size: 20, color: AppColors.positive.ink(context)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l.pubUploaded)),
        ]),
      VideoStuck(:final failure) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
          RqInlineError(videoStuckText(l, failure)),
          RqButton.secondary(label: l.pubTryAgain, onPressed: onAgain),
        ]),
    };
  }
}
