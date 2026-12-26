import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/own_way_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ai_conversation.dart';
import '../../domain/entities/ai_conversation_detail.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';

/// What was chosen in the history: a chat to open, or null for a new one.
typedef AiHistoryChoice = ({AiConversationDetail? chat});

/// Slides in from the start over the blurred chat. Null when it is closed.
///
/// [onDeleted] hears of a deleted chat: it may be the one on screen.
Future<AiHistoryChoice?> showAiHistory(BuildContext context,
        {String? currentId, required ValueChanged<String> onDeleted}) =>
    Navigator.of(context, rootNavigator: true).push(PageRouteBuilder<AiHistoryChoice>(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: RqMotion.of(context, RqMotion.pageIn),
      reverseTransitionDuration: RqMotion.of(context, RqMotion.pageOut),
      pageBuilder: (_, Animation<double> a, __) => BlocProvider<HistoryCubit>(
        create: (_) => getIt<HistoryCubit>()..load(),
        child: _Layer(animation: a, child: _Panel(currentId: currentId, onDeleted: onDeleted)),
      ),
    ));

class _Layer extends StatelessWidget {
  const _Layer({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Animation<double> eased = CurvedAnimation(parent: animation, curve: RqMotion.standard);
    return Stack(children: <Widget>[
      Positioned.fill(
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: AnimatedBuilder(
            animation: eased,
            builder: (_, __) => RqGlass(
              radius: BorderRadius.zero,
              strength: eased.value * 0.5,
              builder: (_, bool blurred) => ColoredBox(
                  color: Colors.black.withValues(alpha: eased.value * (blurred ? 0.35 : 0.6)),
                  child: const SizedBox.expand()),
            ),
          ),
        ),
      ),
      PositionedDirectional(
        start: 0,
        top: 0,
        bottom: 0,
        width: (MediaQuery.sizeOf(context).width * 0.84).clamp(0, 380),
        child: SlideTransition(
          position: Tween<Offset>(begin: Offset(rtl ? 1 : -1, 0), end: Offset.zero).animate(eased),
          child: Material(
            color: dark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(child: child),
          ),
        ),
      ),
    ]);
  }
}

class _Panel extends StatefulWidget {
  const _Panel({required this.currentId, required this.onDeleted});
  final String? currentId;
  final ValueChanged<String> onDeleted;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  final TextEditingController _search = TextEditingController();
  String? _opening;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  HistoryCubit get _cubit => context.read<HistoryCubit>();

  Future<void> _open(AiConversation c) async {
    if (_opening != null) return;
    if (c.id == widget.currentId) return Navigator.of(context).pop();
    setState(() => _opening = c.id);
    final AiConversationDetail? chat = await _cubit.openConversation(c.id);
    if (!mounted) return;
    if (chat != null) return Navigator.of(context).pop<AiHistoryChoice>((chat: chat));
    setState(() => _opening = null);
    AppSnackbar.error(context, AppLocalizations.of(context)!.aiRestoreError);
  }

  Future<void> _options(AiConversation c) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? delete = await RqSheet.show<bool>(
      context: context,
      title: l.aiChatOptions,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext ctx) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        RqListRow(
          leading: const RqIconTile(icon: Icons.edit_outlined, color: AppColors.brandBlue),
          title: l.aiHistoryRename,
          showChevron: false,
          onTap: () => Navigator.of(ctx).pop(false),
        ),
        RqListRow(
          leading: const RqIconTile(icon: Icons.delete_outline_rounded, color: AppColors.negative),
          title: l.aiHistoryDelete,
          showChevron: false,
          onTap: () => Navigator.of(ctx).pop(true),
        ),
      ]),
    );
    if (delete == null || !mounted) return;
    if (!delete) {
      final String? title =
          await RqSheet.show<String>(context: context, title: l.aiHistoryRename, builder: (_) => _Rename(c.title));
      if (title != null && title.isNotEmpty && title != c.title && mounted) await _cubit.rename(c.id, title);
      return;
    }
    final bool sure = await RqDialog.confirm(
            context: context, title: l.aiHistoryDeleteConfirm, confirmLabel: l.aiHistoryDelete, destructive: true) ??
        false;
    if (!sure || !mounted) return;
    if (await _cubit.delete(c.id)) {
      widget.onDeleted(c.id);
    } else if (mounted) {
      AppSnackbar.error(context, l.aiHistoryDeleteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, 0),
        child: Row(children: <Widget>[
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop<AiHistoryChoice>((chat: null)),
                style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.onSurface, minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.add_comment_outlined),
                label: Text(l.aiNewChat, style: AppTextStyles.bodyStrong),
              ),
            ),
          ),
          IconButton(
              tooltip: l.close, onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        child: RqSearchField(
          controller: _search,
          hint: l.aiHistorySearch,
          onChanged: _cubit.search,
          onClear: () {
            _search.clear();
            _cubit.search('');
          },
        ),
      ),
      Expanded(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (_, HistoryState s) => switch (s) {
            HistoryLoading() => const Padding(padding: AppSpacing.page, child: RqSkeletonList()),
            HistoryError(:final Failure failure) => RqErrorState(
                title: l.aiHistoryError, message: failureText(l, failure), retryLabel: l.retry, onRetry: _cubit.load),
            HistoryLoaded() when s.filtered.isEmpty => Center(
                child: Padding(
                  padding: AppSpacing.page,
                  child: Text(s.conversations.isEmpty ? l.aiHistoryEmpty : l.aiHistoryNoMatch,
                      style: AppTextStyles.body, textAlign: TextAlign.center),
                ),
              ),
            HistoryLoaded() => _list(l, s.groups(DateTime.now())),
          },
        ),
      ),
    ]);
  }

  Widget _list(AppLocalizations l, Map<HistoryAge, List<AiConversation>> groups) {
    final List<Object> rows = <Object>[
      for (final MapEntry<HistoryAge, List<AiConversation>> g in groups.entries) ...<Object>[g.key, ...g.value],
    ];
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.lg),
      itemCount: rows.length,
      itemBuilder: (_, int i) => switch (rows[i]) {
        final AiConversation c => _row(l, c),
        final Object age => Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.xs),
            child: Text(
                switch (age as HistoryAge) {
                  HistoryAge.today => l.today,
                  HistoryAge.yesterday => l.crmYesterday,
                  HistoryAge.week => l.aiHistory7,
                  HistoryAge.month => l.aiHistory30,
                  HistoryAge.older => l.aiHistoryOlder,
                },
                style: AppTextStyles.caption),
          ),
      },
    );
  }

  Widget _row(AppLocalizations l, AiConversation c) {
    final bool current = c.id == widget.currentId;
    return Semantics(
      selected: current,
      child: Material(
        color: current ? AppColors.brandTeal.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () => _open(c),
          onLongPress: () => _options(c),
          borderRadius: BorderRadius.circular(14),
          child: Row(children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
                child: OwnWayText(c.title, style: AppTextStyles.body, maxLines: 1),
              ),
            ),
            if (_opening == c.id)
              const SizedBox.square(
                  dimension: 48,
                  child: Center(
                      child: SizedBox.square(dimension: 18, child: CircularProgressIndicator.adaptive(strokeWidth: 2))))
            else
              IconButton(
                  tooltip: l.aiChatOptions, onPressed: () => _options(c), icon: const Icon(Icons.more_horiz_rounded)),
          ]),
        ),
      ),
    );
  }
}

class _Rename extends StatefulWidget {
  const _Rename(this.title);
  final String title;

  @override
  State<_Rename> createState() => _RenameState();
}

class _RenameState extends State<_Rename> {
  late final TextEditingController _title = TextEditingController(text: widget.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() => Navigator.of(context).pop(_title.text.trim());

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        RqField(controller: _title, onSubmitted: (_) => _save()),
        const SizedBox(height: AppSpacing.lg),
        RqButton.primary(label: AppLocalizations.of(context)!.save, onPressed: _save),
      ]);
}
