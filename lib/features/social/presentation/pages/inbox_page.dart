import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../core/widgets/own_way_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/inbox.dart';
import '../cubit/inbox_cubits.dart';
import '../widgets/chat_labels.dart';
import '../widgets/chat_skin.dart';
import '../widgets/inbox_live.dart';

/// Customers' chats from WhatsApp, Messenger and Instagram in one list.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});
  static const String routeName = '/messages';

  @override
  Widget build(BuildContext context) => BlocProvider<InboxCubit>(
        create: (_) => getIt<InboxCubit>()..load(),
        child: Builder(
          builder: (BuildContext ctx) => InboxLive(
            every: const Duration(seconds: 60),
            onNews: () => ctx.read<InboxCubit>().load(quiet: true),
            child: const _View(),
          ),
        ),
      );
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final TextEditingController _search = TextEditingController();
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  InboxCubit get _cubit => context.read<InboxCubit>();

  void _find(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () => _cubit.find(text));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.chatTitle),
      body: Column(children: <Widget>[
        BlocBuilder<InboxCubit, LoadState<InboxView>>(
          builder: (_, LoadState<InboxView> s) =>
              s is LoadDone<InboxView> && !s.data.setup.connected ? const SizedBox.shrink() : _filters(l),
        ),
        Expanded(child: LoadBody<InboxCubit, InboxView>(errorTitle: l.chatError, slivers: _slivers)),
      ]),
    );
  }

  Widget _filters(AppLocalizations l) => Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          child: RqSearchField(
            controller: _search,
            hint: l.chatSearch,
            onChanged: _find,
            onClear: () {
              _search.clear();
              _typing?.cancel();
              _cubit.find('');
            },
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xs),
          child: Row(children: <Widget>[
            for (final ChatFilter f in ChatFilter.values)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: RqChip(label: chatFilterLabel(l, f), selected: _cubit.filter == f, onTap: () => _cubit.show(f)),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(children: <Widget>[
            _AppFilter(
              label: l.chatAll,
              selected: _cubit.platform == null,
              onTap: () => _cubit.only(null),
              child: const Icon(Icons.forum_outlined, size: 22),
            ),
            for (final ChatPlatform p in ChatPlatform.values)
              _AppFilter(
                label: p.label,
                selected: _cubit.platform == p,
                onTap: () => _cubit.only(p),
                child: ExcludeSemantics(child: PlatformIcon(p)),
              ),
          ]),
        ),
      ]);

  List<Widget> _slivers(InboxView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    if (!v.setup.connected || v.chats.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: RqEmptyState(
            icon: Icons.forum_outlined,
            title: v.setup.connected ? l.chatEmpty : l.chatNoChannels,
            message: v.setup.connected ? l.chatEmptyBody : l.chatNoChannelsBody,
          ),
        ),
      ];
    }
    final List<int> waits = <int>[
      for (final Chat c in v.chats)
        if (c.waitingMinutes case final int m) m
    ]..sort();
    return <Widget>[
      for (final String name in v.setup.broken) pageBox(_Broken(name)),
      if (_cubit.filter == ChatFilter.open && waits.isNotEmpty)
        pageBox(RqCard(
          onTap: () => _cubit.show(ChatFilter.waiting),
          child: Row(children: <Widget>[
            const RqIconTile(icon: Icons.hourglass_top_rounded, color: AppColors.warning),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Text(localDigits(l.chatWaitingCount(waits.length)), style: AppTextStyles.bodyStrong),
                Text(l.chatLongest(waitLabel(l, waits.last)), style: AppTextStyles.caption),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded),
          ]),
        )),
      SliverPadding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        sliver: SliverList.separated(
          itemCount: v.chats.length,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 84, endIndent: AppSpacing.lg),
          itemBuilder: (_, int i) => _ChatRow(v.chats[i], onTap: () => context.push('/messages/${v.chats[i].id}')),
        ),
      ),
      if (v.hasMore) pageBox(RqButton.secondary(label: l.ownerShowMore, onPressed: _cubit.more)),
    ];
  }
}

class _Broken extends StatelessWidget {
  const _Broken(this.name);
  final String name;

  @override
  Widget build(BuildContext context) => RqCard(
        onTap: () => context.push('/channels'),
        child: Row(children: <Widget>[
          const RqIconTile(icon: Icons.link_off_rounded, color: AppColors.warning),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(AppLocalizations.of(context)!.chatBroken(isolateText(name)), style: AppTextStyles.body)),
        ]),
      );
}

/// One app in the filter: its own mark, 48 dp to tap.
class _AppFilter extends StatelessWidget {
  const _AppFilter({required this.label, required this.selected, required this.onTap, required this.child});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: label,
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          excludeSemantics: true,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: RqMotion.of(context, RqMotion.fast),
              width: 60,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.brandTeal.withValues(alpha: 0.16) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: child,
            ),
          ),
        ),
      );
}

class _ChatRow extends StatelessWidget {
  const _ChatRow(this.chat, {required this.onTap});
  final Chat chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Chat c = chat;
    final bool fresh = c.unread > 0;
    final List<Widget> badges = <Widget>[
      if (c.waitingMinutes case final int m)
        RqBadge(
            label: l.chatWaits(waitLabel(l, m)), variant: RqBadgeVariant.warning, icon: Icons.hourglass_top_rounded),
      if (c.needsPerson) RqBadge(label: l.chatNeedsPerson, variant: RqBadgeVariant.warning),
      if (c.isOpen && c.rule(DateTime.now()) == ReplyRule.templateOnly)
        RqBadge(label: l.chatTemplateOnly, icon: Icons.lock_outline_rounded),
    ];
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          ChatAvatar(c),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Row(children: <Widget>[
                Expanded(
                  child: OwnWayText(c.name ?? l.chatUnknown, style: AppTextStyles.bodyStrong, maxLines: 1),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (c.lastAt case final DateTime at)
                  Text(chatDay(l, at, time: true),
                      style: AppTextStyles.caption.copyWith(color: fresh ? AppColors.brand.ink(context) : null)),
              ]),
              const SizedBox(height: 2),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                Expanded(
                  child: OwnWayText(
                    c.preview == null ? c.platform.label : previewLabel(l, c.preview!),
                    style: fresh ? AppTextStyles.bodyStrong : AppTextStyles.caption.copyWith(fontSize: 14),
                    maxLines: fresh ? 2 : 1,
                  ),
                ),
                if (fresh)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
                    child: Semantics(
                      label: localDigits(l.chatUnreadCount(c.unread)),
                      excludeSemantics: true,
                      child: RqBadge(label: formatNumber(c.unread), variant: RqBadgeVariant.brand),
                    ),
                  ),
              ]),
              if (badges.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: badges),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
