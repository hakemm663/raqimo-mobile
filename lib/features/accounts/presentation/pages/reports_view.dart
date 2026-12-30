import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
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
import '../widgets/accounts_text.dart';
import 'ledger_page.dart';

/// The four statements, one at a time. Swipe goes to the next.
class ReportsView extends StatefulWidget {
  const ReportsView({required this.report, required this.onChanged, super.key});
  final ReportId report;
  final ValueChanged<ReportId> onChanged;

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  late final PageController _pages = PageController(initialPage: widget.report.index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(ReportId id) {
    if (RqMotion.of(context, RqMotion.pageIn) == Duration.zero) return _pages.jumpToPage(id.index);
    _pages.animateToPage(id.index, duration: RqMotion.of(context, RqMotion.pageIn), curve: RqMotion.standard);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(children: <Widget>[
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 0),
        child: Row(children: <Widget>[
          for (final ReportId id in ReportId.values) ...<Widget>[
            RqChip(label: reportName(l, id), selected: id == widget.report, onTap: () => _go(id)),
            const SizedBox(width: AppSpacing.sm),
          ],
        ]),
      ),
      Expanded(
        child: PageView(
          controller: _pages,
          onPageChanged: (int i) => widget.onChanged(ReportId.values[i]),
          children: <Widget>[
            for (final ReportId id in ReportId.values)
              LoadBody<StatementsCubit, StatementsAnswer>(
                key: PageStorageKey<ReportId>(id),
                errorTitle: l.accError,
                slivers: (StatementsAnswer a) => _parts(context, l, tableOf(id, a.statements)),
              ),
          ],
        ),
      ),
    ]);
  }

  List<Widget> _parts(BuildContext context, AppLocalizations l, ReportTable t) => <Widget>[
        if (t.warn) pageBox(AccountsNote(l.accWarn, good: false)),
        if (t.rows.length <= 1)
          pageBox(RqCard(child: Text(l.accNothing, style: AppTextStyles.body)))
        else
          pageBox(RqCard(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
              for (final ReportRow r in t.rows) _row(context, l, t.id, r),
            ]),
          )),
      ];

  Widget _row(BuildContext context, AppLocalizations l, ReportId id, ReportRow r) {
    final StatementsCubit cubit = context.read<StatementsCubit>();
    final String currency = cubit.books.currency;
    String money(double v) => formatMoney(v, currencyCode: currency);
    final String name = rowName(l, r);
    if (r.kind == RowKind.head) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
        child: Semantics(
          header: true,
          child: Text(name, style: AppTextStyles.bodyStrong.copyWith(color: AppColors.brandTeal.ink(context))),
        ),
      );
    }
    final int sign = r.isCost ? -1 : 1;
    // Of the trial balance the end is the number; the way there is under it.
    final double main = sign * (id == ReportId.trial ? r.values[3]! : r.values.first!) + 0.0;
    final double? before = id == ReportId.trial || r.values.length < 2 ? null : r.values[1];
    final bool strong = r.kind != RowKind.line;
    final Widget row = AmountRow(
      name: name,
      amount: money(main),
      color: accountsRed(context, main),
      strong: strong,
      hint: id == ReportId.trial
          ? '${l.accStart} ${money(r.values[0]!)}\n${l.accDebit} ${money(r.values[1]!)}\n${l.accCredit} ${money(r.values[2]!)}'
          : null,
      amountHint: before == null ? null : l.accBeforeWas(money(sign * before + 0.0)),
      onTap: r.code == null
          ? null
          : () => openLedger(context, code: r.code!, name: name, span: cubit.span, currency: currency),
    );
    return strong
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: r.kind == RowKind.result ? AppColors.brandTeal.withValues(alpha: 0.12) : null,
              // The result is the last row: it follows the corners of the card.
              borderRadius: r.kind == RowKind.result
                  ? const BorderRadius.vertical(bottom: Radius.circular(AppRadius.card))
                  : null,
              border: r.kind == RowKind.result ? null : Border(top: BorderSide(color: Theme.of(context).dividerColor)),
            ),
            child: row,
          )
        : row;
  }
}
