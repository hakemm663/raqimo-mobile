import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/load_error.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_comment.dart';
import '../cubit/post_activity_cubits.dart';
import '../widgets/comments_tab.dart';
import '../widgets/post_bits.dart';
import '../widgets/reply_sheet.dart';
import '../widgets/results_tab.dart';

enum PostsTab { comments, results }

/// Comments on the pages of the business, and how its posts did. A notice
/// opens it on its tab, and on [commentId] when it was about one comment.
class PostsPage extends StatelessWidget {
  const PostsPage({this.tab, this.commentId, super.key});
  final PostsTab? tab;
  final String? commentId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<SocialActivityCubit>(create: (_) => getIt<SocialActivityCubit>()..open()),
          BlocProvider<CommentsCubit>(create: (_) => getIt<CommentsCubit>()..load()),
        ],
        child: PostsView(tab: tab ?? PostsTab.comments, commentId: commentId),
      );
}

@visibleForTesting
class PostsView extends StatefulWidget {
  const PostsView({this.tab = PostsTab.comments, this.commentId, super.key});
  final PostsTab tab;
  final String? commentId;

  @override
  State<PostsView> createState() => _PostsViewState();
}

class _PostsViewState extends State<PostsView> {
  late PostsTab _tab = widget.tab;

  /// The comment of the notice, until it was opened once.
  late String? _asked = widget.commentId;

  void _again() {
    unawaited(context.read<CommentsCubit>().load(quiet: true));
    unawaited(context.read<SocialActivityCubit>().load(quiet: true));
  }

  /// Opens the comment a notice was about once both lists are there. One that
  /// is not waiting any more is looked for among all of them.
  void _openAsked() {
    final LoadState<CommentsData> c = context.read<CommentsCubit>().state;
    final LoadState<ActivityData> a = context.read<SocialActivityCubit>().state;
    final String? id = _asked;
    if (id == null || c is! LoadDone<CommentsData> || a is! LoadDone<ActivityData>) return;
    final CommentsCubit cubit = context.read<CommentsCubit>();
    final PostComment? found = c.data.comments.where((PostComment x) => x.id == id).firstOrNull;
    if (found == null && cubit.filter != CommentFilter.all) {
      unawaited(cubit.show(CommentFilter.all));
      return;
    }
    _asked = null;
    if (found == null) return;
    unawaited(openComment(
      context,
      comment: found,
      channel: a.data.activity.channel(found.channelId),
      cubit: cubit,
      canAnswer: c.data.canAnswer,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.postsTitle),
      body: LiveRefresh(
        routes: const <String>{'social-publishing'},
        onNews: _again,
        child: MultiBlocListener(
          listeners: <BlocListener<dynamic, dynamic>>[
            BlocListener<CommentsCubit, LoadState<CommentsData>>(listener: (_, __) => _openAsked()),
            BlocListener<SocialActivityCubit, LoadState<ActivityData>>(
              listener: (BuildContext context, LoadState<ActivityData> s) => _openAsked(),
            ),
          ],
          child: BlocBuilder<SocialActivityCubit, LoadState<ActivityData>>(
            builder: (BuildContext context, LoadState<ActivityData> s) => switch (s) {
              LoadBusy<ActivityData>() => const Padding(
                  padding: AppSpacing.page,
                  child: Column(children: <Widget>[
                    RqSkeleton(height: 48, radius: AppRadius.input),
                    SizedBox(height: AppSpacing.lg),
                    RqSkeleton(height: 130, radius: AppRadius.card),
                    SizedBox(height: AppSpacing.md),
                    RqSkeleton(height: 130, radius: AppRadius.card),
                  ]),
                ),
              LoadFailed<ActivityData>(:final failure) => LoadErrorState(
                  title: l.postsLoadError,
                  failure: failure,
                  onRetry: context.read<SocialActivityCubit>().load,
                ),
              LoadDone<ActivityData>(:final ActivityData data) when data.activity.channels.isEmpty => Center(
                  child: RqEmptyState(
                    icon: Icons.link_rounded,
                    title: l.postsNoPages,
                    message: l.postsNoPagesBody,
                    actionLabel: data.canSetMode ? l.postsConnect : null,
                    onAction: data.canSetMode ? () => connectMeta(context) : null,
                  ),
                ),
              LoadDone<ActivityData>(:final ActivityData data) => Column(children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
                    child: RqSegmented(
                      segments: <String>[l.postsTabComments, l.postsTabResults],
                      index: _tab.index,
                      onChanged: (int i) => setState(() => _tab = PostsTab.values[i]),
                    ),
                  ),
                  Expanded(
                    child: switch (_tab) {
                      PostsTab.comments => CommentsTab(data: data),
                      PostsTab.results => ResultsTab(data: data),
                    },
                  ),
                ]),
            },
          ),
        ),
      ),
    );
  }
}
