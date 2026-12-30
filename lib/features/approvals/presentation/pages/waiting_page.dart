import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_error.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../attendance/presentation/widgets/attendance_text.dart';
import '../../domain/entities/waiting_card.dart';
import '../cubit/waiting_cubit.dart';
import '../widgets/waiting_card_view.dart';

/// Everything that needs this person's yes or no. [cardId] is the one a
/// notification was about: it comes first.
class WaitingPage extends StatefulWidget {
  const WaitingPage({this.cardId, this.approve = false, super.key});
  final String? cardId;

  /// The person said yes in the notification itself, on an unlocked phone.
  final bool approve;

  @override
  State<WaitingPage> createState() => _WaitingPageState();
}

class _WaitingPageState extends State<WaitingPage> {
  /// The card of the notification was on the list, so its going is our doing.
  bool _found = false;
  late bool _approve = widget.approve;

  @override
  void initState() {
    super.initState();
    context.read<WaitingCubit>().load().then((_) => _answerAsked());
  }

  /// Only the one card of the notification, only once, and only as the server
  /// has it now.
  void _answerAsked() {
    if (!mounted || !_approve) return;
    if (context.read<WaitingCubit>().state case WaitingLoaded(:final List<WaitingCard> cards)) {
      _approve = false;
      final WaitingCard? card = cards.where((WaitingCard c) => c.id == widget.cardId).firstOrNull;
      if (card != null && !card.ended(DateTime.now())) _answer(card, approve: true);
    }
  }

  Future<void> _answer(WaitingCard card, {required bool approve}) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    String? note;
    if (!approve && card.source == WaitingSource.workflow) {
      note = await RqSheet.show<String>(
        context: context,
        title: l.waitRefuseTitle,
        builder: (_) => _Refuse(label: waitingLook(l, card).no),
      );
      if (note == null || !mounted) return;
    }
    final Either<Failure, WaitingAnswer>? result =
        await context.read<WaitingCubit>().answer(card, approve: approve, note: note);
    if (result == null || !mounted) return;
    result.fold(
      (Failure f) => AppSnackbar.error(context, f is NetworkFailure ? l.waitOffline : failureText(l, f)),
      (WaitingAnswer a) {
        if (a.soldOut) return AppSnackbar.error(context, l.waitSoldOut);
        final bool leave = card.source == WaitingSource.leave;
        AppSnackbar.success(
          context,
          approve ? (leave ? l.waitLeaveYes : l.waitDoneYes) : (leave ? l.waitLeaveNo : l.waitDoneNo),
        );
        final String? made = approve ? _pathOf(a) : null;
        if (made != null) context.push(made);
      },
    );
  }

  static String? _pathOf(WaitingAnswer a) => switch ((a.subjectType, a.subjectId)) {
        ('orders', final String id) => '/orders/$id',
        ('proposals', final String id) => '/proposals/$id',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: l.waitTitle),
      body: RqRefresh(
        onRefresh: context.read<WaitingCubit>().load,
        child: BlocBuilder<WaitingCubit, WaitingState>(
          builder: (BuildContext context, WaitingState s) => CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              switch (s) {
                WaitingLoading() => SliverPadding(
                    padding: AppSpacing.page,
                    sliver: SliverList.separated(
                      itemCount: 3,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, __) => const RqSkeleton(height: 170, radius: AppRadius.card),
                    ),
                  ),
                WaitingFailed(:final Failure failure) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: LoadErrorState(
                      title: l.waitLoadError,
                      failure: failure,
                      onRetry: context.read<WaitingCubit>().load,
                    ),
                  ),
                WaitingLoaded(cards: <WaitingCard>[]) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: RqEmptyState(
                      icon: Icons.check_circle_outline_rounded,
                      title: l.waitEmpty,
                      message: widget.cardId != null && !_found ? l.waitGone : l.waitEmptyBody,
                    ),
                  ),
                WaitingLoaded(:final List<WaitingCard> cards, :final Set<String> answering) => SliverPadding(
                    padding: AppSpacing.page,
                    sliver: SliverToBoxAdapter(child: _list(l, cards, answering)),
                  ),
              },
              SliverPadding(padding: EdgeInsets.only(bottom: pageBottomPadding(context))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(AppLocalizations l, List<WaitingCard> cards, Set<String> answering) {
    final Color soft =
        Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final bool here = cards.any((WaitingCard c) => c.id == widget.cardId);
    _found = _found || here;
    return LiveTick(
      running: true,
      every: const Duration(seconds: 30),
      builder: (_, DateTime now) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(
          widget.cardId != null && !_found ? l.waitGone : l.waitIntro,
          style: AppTextStyles.body.copyWith(color: soft),
        ),
        for (final WaitingCard c in <WaitingCard>[
          ...cards.where((WaitingCard c) => c.id == widget.cardId),
          ...cards.where((WaitingCard c) => c.id != widget.cardId),
        ])
          Padding(
            key: ValueKey<String>(c.id),
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: WaitingCardView(
              card: c,
              now: now,
              busy: answering.contains(c.id),
              onYes: () => _answer(c, approve: true),
              onNo: () => _answer(c, approve: false),
            ),
          ),
      ]),
    );
  }
}

/// Asks once more, with room for a reason. Gives the reason back, maybe empty;
/// null when the person changed their mind.
class _Refuse extends StatefulWidget {
  const _Refuse({required this.label});
  final String label;

  @override
  State<_Refuse> createState() => _RefuseState();
}

class _RefuseState extends State<_Refuse> {
  final TextEditingController _why = TextEditingController();

  @override
  void dispose() {
    _why.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(
        controller: _why,
        label: l.waitWhy,
        maxLines: 3,
        inputFormatters: <TextInputFormatter>[LengthLimitingTextInputFormatter(500)],
      ),
      const SizedBox(height: AppSpacing.lg),
      RqButton.secondary(label: widget.label, onPressed: () => Navigator.of(context).pop(_why.text)),
      const SizedBox(height: AppSpacing.sm),
      RqButton.ghost(label: l.cancel, expand: true, onPressed: () => Navigator.of(context).pop()),
    ]);
  }
}
