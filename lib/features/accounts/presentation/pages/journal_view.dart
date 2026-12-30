import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';
import '../cubit/accounts_cubits.dart';
import '../widgets/accounts_parts.dart';
import '../widgets/accounts_text.dart';
import '../widgets/entry_sheet.dart';
import '../widgets/web_row.dart';
import 'ledger_page.dart';

/// Every entry of the period, newest first.
class JournalTab extends StatelessWidget {
  const JournalTab({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<StatementsCubit, LoadState<StatementsAnswer>>(builder: (BuildContext context, _) {
        final StatementsCubit c = context.read<StatementsCubit>();
        return BlocProvider<JournalCubit>(
          key: ValueKey<Span>(c.span),
          create: (_) => getIt<JournalCubit>(param1: c.span)..load(),
          child: _Journal(c.books.currency),
        );
      });
}

class _Journal extends StatefulWidget {
  const _Journal(this.currency);
  final String currency;
  @override
  State<_Journal> createState() => _JournalState();
}

class _JournalState extends State<_Journal> {
  final TextEditingController _search = TextEditingController();
  Timer? _wait;

  @override
  void dispose() {
    _wait?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 350), () => _run(context.read<JournalCubit>().search(text)));
  }

  Future<void> _run(Future<Failure?> job) async {
    final Failure? f = await job;
    if (f != null && mounted) AppSnackbar.error(context, failureText(AppLocalizations.of(context)!, f));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return LoadBody<JournalCubit, JournalView>(errorTitle: l.accError, slivers: (JournalView v) => _parts(l, v));
  }

  List<Widget> _parts(AppLocalizations l, JournalView v) {
    final List<Entry> shown = v.shown;
    final bool searching = v.query.trim().isNotEmpty;
    return <Widget>[
      pageBox(RqSearchField(controller: _search, hint: l.accSearch, onChanged: _typed)),
      if (searching && v.busy)
        pageBox(Row(children: <Widget>[
          const SizedBox.square(dimension: 18, child: CircularProgressIndicator.adaptive(strokeWidth: 2)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(l.accReading)),
        ])),
      if (shown.isEmpty && !v.busy)
        pageBox(RqEmptyState(
            icon: searching ? Icons.search_off_rounded : Icons.menu_book_outlined,
            title: searching ? l.accNoMatch : l.accNoEntries))
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
          sliver: SliverList.separated(
            itemCount: shown.length,
            separatorBuilder: (_, __) => const RqRowDivider(startInset: AppSpacing.lg),
            itemBuilder: (BuildContext context, int i) {
              final Entry e = shown[i];
              return AmountRow(
                name: isolateText(e.memo),
                hint: '${l.accNo} ${e.number} · ${entryType(l, e)} · ${formatDate(e.day)}',
                amount: formatMoney(e.amount, currencyCode: widget.currency),
                onTap: () => showEntry(context, e, v.names, currency: widget.currency),
              );
            },
          ),
        ),
      if (v.hasMore && !searching)
        pageBox(MoreButton(
            shown: v.entries.length,
            total: v.total,
            busy: v.busy,
            onTap: () => _run(context.read<JournalCubit>().more()))),
      pageBox(const AccountsWebRow(), top: AppSpacing.xl),
    ];
  }
}
