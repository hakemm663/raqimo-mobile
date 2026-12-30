import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/meta_connect.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';

/// The mark of Facebook or Instagram.
class PageMark extends StatelessWidget {
  const PageMark({required this.instagram, this.size = 20, super.key});
  final bool instagram;
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        instagram ? 'assets/icons/instagram.svg' : 'assets/icons/facebook.svg',
        width: size,
        height: size,
        semanticsLabel: instagram ? 'Instagram' : 'Facebook',
      );
}

/// The picture of a post. Links of Meta end after a while: then its kind.
class PostPicture extends StatelessWidget {
  const PostPicture(this.url, {required this.size, this.kind = PostKind.post, this.radius = AppRadius.sm, super.key});
  final String? url;

  /// Null fills the width as a square.
  final double? size;
  final PostKind kind;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final Widget none = ColoredBox(
      color: AppColors.brandBlue.withValues(alpha: 0.10),
      child: Center(
        child: Icon(
          kind == PostKind.post ? Icons.image_outlined : Icons.movie_outlined,
          color: AppColors.brandBlue.ink(context),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        child: AspectRatio(
          aspectRatio: 1,
          child: url == null
              ? none
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  cacheWidth: ((size ?? 420) * MediaQuery.devicePixelRatioOf(context)).round(),
                  excludeFromSemantics: true,
                  errorBuilder: (_, __, ___) => none,
                ),
        ),
      ),
    );
  }
}

/// One card for everything Meta did not allow, instead of empty numbers nobody
/// understands. Nothing when nothing is missing.
class MetaGapNotice extends StatelessWidget {
  const MetaGapNotice({required this.channels, required this.gap, required this.canConnect, super.key});
  final List<PostChannel> channels;
  final MetaGap gap;
  final bool canConnect;

  static bool needed(List<PostChannel> channels, MetaGap gap) => channels.any((PostChannel c) => c.lacks(gap));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final List<PostChannel> hit = channels.where((PostChannel c) => c.lacks(gap)).toList();
    final List<PostChannel> refused = hit.where((PostChannel c) => c.problem == 'permission_missing').toList();
    final Set<String> permissions = <String>{
      for (final PostChannel c in hit) ...c.missingFor(gap),
      if (refused.isNotEmpty && gap == MetaGap.numbers)
        for (final PostChannel c in refused) ...c.missing,
    };
    String names(List<PostChannel> of) =>
        of.map((PostChannel c) => isolateText(c.name)).join(l.localeName == 'ar' ? '، ' : ', ');
    final String text = permissions.isEmpty && refused.isEmpty
        ? l.postsGapOther(names(hit))
        : gap == MetaGap.comments
            ? l.postsGapComments(names(hit))
            : refused.isNotEmpty
                ? l.postsGapPosts(names(refused))
                : l.postsGapNumbers(names(hit));
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          const RqIconTile(icon: Icons.lock_outline_rounded, color: AppColors.warning),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(text),
              if (permissions.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l.postsPermission(isolateText(permissions.join(', '))),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ]),
          ),
        ]),
        if (canConnect) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          RqButton.secondary(label: l.postsConnectAgain, onPressed: () => connectMeta(context)),
        ],
      ]),
    );
  }
}

Future<void> connectMeta(BuildContext context) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  if (!await openMetaConnect() && context.mounted) AppSnackbar.error(context, l.errorTryAgain);
}
