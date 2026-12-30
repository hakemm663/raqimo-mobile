import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/live/live_refresh.dart';
import '../../../../core/share/shared_inbox.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_error.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/post_activity.dart';
import '../../domain/entities/post_comment.dart';
import '../../domain/entities/social_post.dart';
import '../cubit/post_activity_cubits.dart';
import '../cubit/posts_cubit.dart';
import '../widgets/comments_tab.dart';
import '../widgets/post_bits.dart';
import '../widgets/post_sheet.dart';
import '../widgets/posts_tab.dart';
import '../widgets/reply_sheet.dart';
import '../widgets/results_tab.dart';
import 'composer_page.dart';

enum PostsTab { posts, comments, results }

/// Comments on the pages of the business, and how its posts did. A notice
/// opens it on its tab, and on [commentId] when it was about one comment.
class PostsPage extends StatelessWidget {
  const PostsPage({this.tab, this.commentId, this.postId, this.reply, this.shared, super.key});
  final PostsTab? tab;
  final String? commentId;
  final String? postId;

  /// Written in the notification of [commentId]: goes out as soon as it is open.
  final String? reply;

  /// A photo or video from another app: opens as a new post.
  final SharedFile? shared;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<SocialActivityCubit>(create: (_) => getIt<SocialActivityCubit>()..open()),
          BlocProvider<CommentsCubit>(create: (_) => getIt<CommentsCubit>()..load()),
          BlocProvider<PostsCubit>(create: (_) => getIt<PostsCubit>()..load()),
        ],
        child:
            PostsView(tab: tab ?? PostsTab.posts, commentId: commentId, postId: postId, reply: reply, shared: shared),
      );
}

@visibleForTesting
class PostsView extends StatefulWidget {
  const PostsView({this.tab = PostsTab.posts, this.commentId, this.postId, this.reply, this.shared, super.key});
  final PostsTab tab;
  final String? commentId;
  final String? postId;
  final String? reply;
  final SharedFile? shared;

  @override
  State<PostsView> createState() => _PostsViewState();
}

class _PostsViewState extends State<PostsView> {
  late PostsTab _tab = widget.tab;

  /// The comment of the notice, until it was opened once.
  late String? _asked = widget.commentId;

  /// The post of the notice, until it was opened once.
  late String? _askedPost = widget.postId;

  void _again() {
    unawaited(context.read<PostsCubit>().load(quiet: true));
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
    if (found == null) {
      if (widget.reply != null) AppSnackbar.error(context, AppLocalizations.of(context)!.cmtReplyLost);
      return;
    }
    unawaited(openComment(
      context,
      comment: found,
      channel: a.data.activity.channel(found.channelId),
      cubit: cubit,
      canAnswer: c.data.canAnswer,
      send: widget.reply,
    ));
  }

  /// What another app shared, until it was opened once.
  late SharedFile? _shared = widget.shared;

  void _openShared() {
    final LoadState<PostsData> p = context.read<PostsCubit>().state;
    final SharedFile? file = _shared;
    if (file == null || p is! LoadDone<PostsData>) return;
    if (context.read<SocialActivityCubit>().state is! LoadDone<ActivityData>) return;
    _shared = null;
    if (!p.data.canPublish) return AppSnackbar.info(context, AppLocalizations.of(context)!.pubSharedNo);
    unawaited(_compose(null, ComposerOpen.edit, null, file));
  }

  void _openAskedPost() {
    final String? id = _askedPost;
    final PostsCubit cubit = context.read<PostsCubit>();
    if (id == null || cubit.state is! LoadDone<PostsData>) return;
    if (context.read<SocialActivityCubit>().state is! LoadDone<ActivityData>) return;
    _askedPost = null;
    final SocialPost? post = cubit.post(id);
    if (post != null) _open(post);
  }

  List<PostChannel> get _channels => switch (context.read<SocialActivityCubit>().state) {
        LoadDone<ActivityData>(:final ActivityData data) => data.activity.channels,
        _ => const <PostChannel>[],
      };

  void _open(SocialPost post) {
    final PostsCubit cubit = context.read<PostsCubit>();
    if (cubit.state case LoadDone<PostsData>(:final PostsData data)) {
      unawaited(openPost(context,
          post: post, channels: _channels, cubit: cubit, data: data, onEdit: (SocialPost p) => unawaited(_compose(p))));
    }
  }

  /// Held down: change, plan, copy or delete.
  Future<void> _hold(SocialPost post) async {
    final PostsCubit cubit = context.read<PostsCubit>();
    if (cubit.state case LoadDone<PostsData>(:final PostsData data) when data.canWrite) {
      unawaited(HapticFeedback.mediumImpact());
      switch (await askPostChoice(context, post, data)) {
        case null:
          return;
        case PostChoice.edit:
          return _compose(post);
        case PostChoice.plan:
          return _compose(post, ComposerOpen.plan);
        case PostChoice.copy:
          return _compose(post, ComposerOpen.copy);
        case PostChoice.delete:
          if (!mounted || !await askDeletePost(context)) return;
          final Failure? f = await cubit.remove(post);
          if (!mounted) return;
          final AppLocalizations l = AppLocalizations.of(context)!;
          f == null ? AppSnackbar.success(context, l.pubDeleted) : AppSnackbar.error(context, failureText(l, f));
      }
    }
  }

  Future<void> _compose(
      [SocialPost? post, ComposerOpen open = ComposerOpen.edit, DateTime? day, SharedFile? shared]) async {
    final PostsCubit cubit = context.read<PostsCubit>();
    if (cubit.state case LoadDone<PostsData>(:final PostsData data)) {
      final SocialPost? done = await context.push<SocialPost>(
        '/posts/new',
        extra: (channels: _channels, post: post, canPublish: data.canPublish, open: open, day: day, shared: shared),
      );
      if (!mounted) return;
      unawaited(cubit.load(quiet: true));
      if (done != null) tellOutcome(context, done);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool canNew = context.select((PostsCubit c) => switch (c.state) {
              LoadDone<PostsData>(:final PostsData data) => data.canWrite,
              _ => false,
            }) &&
        context.select((SocialActivityCubit c) => switch (c.state) {
              LoadDone<ActivityData>(:final ActivityData data) => data.activity.channels.isNotEmpty,
              _ => false,
            });
    final int waiting = context.select((CommentsCubit c) =>
        switch (c.state) { LoadDone<CommentsData>(:final CommentsData data) => data.waiting, _ => 0 });
    return Scaffold(
      appBar: RqAppBar(title: l.postsTitle, actions: <Widget>[
        if (canNew && _tab == PostsTab.posts)
          RqIconChip(tooltip: l.pubNew, onTap: _compose, child: const Icon(Icons.add_rounded)),
      ]),
      body: LiveRefresh(
        routes: const <String>{'social-publishing'},
        onNews: _again,
        child: MultiBlocListener(
          listeners: <BlocListener<dynamic, dynamic>>[
            BlocListener<CommentsCubit, LoadState<CommentsData>>(listener: (_, __) => _openAsked()),
            BlocListener<PostsCubit, LoadState<PostsData>>(listener: (_, __) {
              _openAskedPost();
              _openShared();
            }),
            BlocListener<SocialActivityCubit, LoadState<ActivityData>>(
              listener: (_, __) {
                _openAsked();
                _openAskedPost();
                _openShared();
              },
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
                      segments: <String>[
                        l.postsTabPosts,
                        waiting > 0 && MediaQuery.textScalerOf(context).scale(1) <= 1.3
                            ? l.cmtTab(formatNumber(waiting))
                            : l.postsTabComments,
                        l.postsTabResults,
                      ],
                      index: _tab.index,
                      onChanged: (int i) => setState(() => _tab = PostsTab.values[i]),
                    ),
                  ),
                  Expanded(
                    child: switch (_tab) {
                      PostsTab.posts => PostsTabView(
                          channels: data.activity.channels,
                          onOpen: _open,
                          onHold: _hold,
                          onNew: _compose,
                          onPlan: (DateTime day) => _compose(null, ComposerOpen.edit, day),
                        ),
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
