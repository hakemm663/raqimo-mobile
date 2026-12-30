import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts_usecases.dart';
import '../../domain/statement_table.dart';
import '../cubit/accounts_cubits.dart';
import '../widgets/accounts_parts.dart';
import '../widgets/export_sheet.dart';
import '../widgets/period_bar.dart';
import 'closing_view.dart';
import 'journal_view.dart';
import 'overview_view.dart';
import 'reports_view.dart';

/// The books of the business, for the owner, admins and the accountant. They
/// keep themselves; here they are read, sent and closed.
class AccountsPage extends StatelessWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<BooksCubit>(
        create: (_) => getIt<BooksCubit>()..load(),
        child: Builder(builder: (BuildContext context) {
          final AppLocalizations l = AppLocalizations.of(context)!;
          final BooksView? v = context.select<BooksCubit, BooksView?>(
              (BooksCubit c) => switch (c.state) { LoadDone<BooksView>(:final BooksView data) => data, _ => null });
          if (v != null && v.books.on) {
            return BlocProvider<StatementsCubit>(
              // A closed or opened month changes the books, not the period.
              key: ValueKey<DateTime?>(v.savedAt),
              create: (_) => getIt<StatementsCubit>(param1: v.books, param2: v.savedSpan)..load(),
              child: _Open(v),
            );
          }
          return Scaffold(
            appBar: RqAppBar(title: l.accTitle),
            body: LoadBody<BooksCubit, BooksView>(
                errorTitle: l.accError, slivers: (_) => <Widget>[pageBox(const _TurnOn(), top: AppSpacing.lg)]),
          );
        }),
      );
}

class _TurnOn extends StatefulWidget {
  const _TurnOn();
  @override
  State<_TurnOn> createState() => _TurnOnState();
}

class _TurnOnState extends State<_TurnOn> {
  bool _busy = false;
  Failure? _failure;

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? f = await context.read<BooksCubit>().start();
    if (mounted) {
      setState(() {
        _busy = false;
        _failure = f;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return RqCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        Text(l.accOffTitle, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.sm),
        Text(l.accOffBody, style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.lg),
        if (_failure != null) RqInlineError(failureText(l, _failure!)),
        RqButton.primary(label: l.accOffGo, loading: _busy, onPressed: _busy ? null : _go),
        const SizedBox(height: AppSpacing.md),
        Text(l.accOffNote, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}

class _Open extends StatefulWidget {
  const _Open(this.view);
  final BooksView view;
  @override
  State<_Open> createState() => _OpenState();
}

class _OpenState extends State<_Open> {
  AccountsTab _tab = AccountsTab.overview;
  ReportId _report = ReportId.profit;

  void _show(ReportId id) => setState(() {
        _tab = AccountsTab.reports;
        _report = id;
      });

  Future<void> _export({bool all = false}) => showExportSheet(
        context,
        view: widget.view,
        span: context.read<StatementsCubit>().span,
        tab: _tab,
        report: _report,
        startWithAll: all,
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final BooksView v = widget.view;
    final DateTime? statementsSaved = context.select<StatementsCubit, DateTime?>((StatementsCubit c) =>
        switch (c.state) { LoadDone<StatementsAnswer>(:final StatementsAnswer data) => data.savedAt, _ => null });
    return Scaffold(
      appBar: RqAppBar(title: l.accTitle, actions: <Widget>[
        RqIconChip(tooltip: l.accShare, onTap: _export, child: const Icon(Icons.ios_share_rounded)),
      ]),
      bottomNavigationBar: _tab == AccountsTab.overview
          ? RqActionBar(
              primary: RqButton.primary(
                  label: l.accSend, icon: Icons.table_view_outlined, onPressed: () => _export(all: true)))
          : null,
      body: Column(children: <Widget>[
        if (v.savedAt ?? statementsSaved case final DateTime at)
          RqOfflineBanner(
            message: l.accSaved(formatDateTime(at)),
            retryLabel: l.retry,
            onRetry: () {
              context.read<BooksCubit>().load(quiet: true);
              if (v.savedAt == null) context.read<StatementsCubit>().load(quiet: true);
            },
          ),
        RqTabs(
          scrollable: true,
          tabs: <String>[l.accTabNow, l.accTabReports, l.accTabJournal, l.accTabClose],
          index: _tab.index,
          onChanged: (int i) => setState(() => _tab = AccountsTab.values[i]),
        ),
        if (_tab != AccountsTab.closing) const PeriodBar(),
        if (v.books.problems > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: AccountsNote(l.accProblems(formatNumber(v.books.problems)), good: false),
          ),
        Expanded(
          child: switch (_tab) {
            AccountsTab.overview => OverviewView(onReport: _show),
            AccountsTab.reports =>
              ReportsView(report: _report, onChanged: (ReportId id) => setState(() => _report = id)),
            AccountsTab.journal => const JournalTab(),
            AccountsTab.closing => ClosingView(v),
          },
        ),
      ]),
    );
  }
}
