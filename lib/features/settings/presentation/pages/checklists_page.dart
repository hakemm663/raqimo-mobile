import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workspace/presentation/role_label.dart';
import '../../domain/checklist.dart';
import '../cubit/checklists_cubit.dart';
import 'checklist_form_page.dart';

/// The tasks a team gets when a deal is won or an invoice is paid.
class ChecklistsPage extends StatelessWidget {
  const ChecklistsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ChecklistsCubit>(
        create: (_) => getIt<ChecklistsCubit>()..load(),
        child: const _ChecklistsView(),
      );
}

(IconData, Color, String) triggerLook(AppLocalizations l, ChecklistTrigger t) => switch (t) {
      ChecklistTrigger.dealWon => (Icons.handshake_outlined, AppColors.brandTeal, l.clWon),
      ChecklistTrigger.invoicePaid => (Icons.payments_outlined, AppColors.positive, l.clPaid),
      ChecklistTrigger.manual => (Icons.touch_app_outlined, AppColors.brandBlue, l.clManual),
    };

String dueText(AppLocalizations l, int days) => days == 0 ? l.clSameDay : localDigits(l.clDay(days));

class _ChecklistsView extends StatefulWidget {
  const _ChecklistsView();

  @override
  State<_ChecklistsView> createState() => _ChecklistsViewState();
}

class _ChecklistsViewState extends State<_ChecklistsView> {
  bool _suggesting = false;

  void _say(String text, {bool bad = false}) =>
      RqToast.show(context, text, variant: bad ? RqToastVariant.error : RqToastVariant.success);

  Future<void> _suggest() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() => _suggesting = true);
    final Either<Failure, int> r = await context.read<ChecklistsCubit>().addSuggested();
    if (!mounted) return;
    setState(() => _suggesting = false);
    r.fold((Failure f) => _say(failureText(l, f), bad: true), (int n) => _say(localDigits(l.clAdded(n))));
  }

  Future<void> _open([Checklist list = const Checklist()]) async {
    final ChecklistsCubit cubit = context.read<ChecklistsCubit>();
    final bool? saved = await Navigator.of(context, rootNavigator: true)
        .push<bool>(MaterialPageRoute<bool>(builder: (_) => ChecklistFormPage(cubit: cubit, list: list)));
    if (saved == true && mounted) _say(AppLocalizations.of(context)!.clSaved);
  }

  Future<void> _switch(Checklist list, bool on) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Failure? f = await context.read<ChecklistsCubit>().setActive(list, active: on);
    if (f != null && mounted) _say(failureText(l, f), bad: true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final LoadState<ChecklistsView> state = context.watch<ChecklistsCubit>().state;
    final bool canEdit = state is LoadDone<ChecklistsView> && state.data.canEdit;
    return Scaffold(
      appBar: RqAppBar(title: l.settingsChecklists, actions: <Widget>[
        if (canEdit) RqIconChip(tooltip: l.clNew, onTap: _open, child: const Icon(Icons.add_rounded)),
      ]),
      body: LoadBody<ChecklistsCubit, ChecklistsView>(
        errorTitle: l.clLoadError,
        slivers: (ChecklistsView v) => <Widget>[
          if (v.lists.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: RqEmptyState(
                title: l.clEmpty,
                message: v.canEdit ? l.clEmptyHint : null,
                icon: Icons.checklist_rounded,
                actionLabel: v.canEdit ? l.clSuggested : null,
                onAction: v.canEdit && !_suggesting ? _suggest : null,
              ),
            )
          else ...<Widget>[
            pageBox(Text(v.canEdit ? l.clIntro : l.settingsReadOnly, style: Theme.of(context).textTheme.bodySmall)),
            for (final Checklist c in v.lists)
              pageBox(_ListCard(
                list: c,
                onTap: v.canEdit ? () => _open(c) : null,
                onSwitch: v.canEdit ? (bool on) => _switch(c, on) : null,
              )),
            if (v.canEdit)
              pageBox(
                RqButton.secondary(
                    label: l.clSuggested, icon: Icons.auto_awesome_outlined, loading: _suggesting, onPressed: _suggest),
                top: AppSpacing.xl,
              ),
          ],
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.list, required this.onTap, required this.onSwitch});
  final Checklist list;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onSwitch;

  static const int _shown = 4;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? quiet = Theme.of(context).textTheme.bodySmall;
    final (IconData icon, Color color, String runs) = triggerLook(l, list.trigger);
    final Color line = Theme.of(context).dividerColor;
    return RqCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Row(children: <Widget>[
          RqIconTile(icon: icon, color: list.active ? color : AppColors.darkTextSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text(isolateText(list.name), style: AppTextStyles.bodyStrong),
              Text('$runs · ${localDigits(l.clSteps(list.steps.length))}', style: quiet),
            ]),
          ),
          Semantics(
            label: list.name,
            child: Switch.adaptive(value: list.active, activeTrackColor: AppColors.positive, onChanged: onSwitch),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),
        for (int i = 0; i < list.steps.length && i < _shown; i++)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              SizedBox(
                width: 40,
                child: Column(children: <Widget>[
                  const SizedBox(height: 5),
                  Icon(Icons.circle, size: 9, color: list.active ? color : line),
                  if (i < list.steps.length - 1 && i < _shown - 1)
                    Expanded(child: Container(width: 1.5, margin: const EdgeInsets.only(top: 3), color: line)),
                ]),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    Text(isolateText(list.steps[i].title), style: AppTextStyles.body),
                    Text('${whoText(l, list.steps[i])} · ${dueText(l, list.steps[i].dueDays)}', style: quiet),
                  ]),
                ),
              ),
            ]),
          ),
        if (list.steps.length > _shown)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 52),
            child: Text(localDigits(l.clMore(list.steps.length - _shown)), style: quiet),
          ),
      ]),
    );
  }
}

String whoText(AppLocalizations l, ChecklistStep s) => s.role != null
    ? roleLabel(l, s.role!)
    : s.jobTitle == null
        ? l.clAnyone
        : isolateText(s.jobTitle!);
