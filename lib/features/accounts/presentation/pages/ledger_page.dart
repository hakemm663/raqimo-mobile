import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../cubit/accounts_cubits.dart';
import '../widgets/accounts_parts.dart';
import '../widgets/accounts_text.dart';
import '../widgets/entry_sheet.dart';

Future<void> _push(BuildContext context, Widget page) =>
    Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(builder: (_) => page));

/// Every movement behind the number of one account.
Future<void> openLedger(BuildContext context,
        {required String code, required String name, required Span span, required String currency}) =>
    _push(context, LedgerPage(code: code, name: name, span: span, currency: currency));

/// A number made of more than one account: its parts first.
Future<void> openLines(BuildContext context,
        {required String title, required List<AccountLine> lines, required Span span, required String currency}) =>
    lines.length == 1
        ? openLedger(context,
            code: lines.single.code,
            name: lines.single.name.of(AppLocalizations.of(context)!.localeName),
            span: span,
            currency: currency)
        : _push(
            context,
            _PartsPage(title: title, span: span, currency: currency, parts: <(String, String, double)>[
              for (final AccountLine x in lines)
                (x.code, x.name.of(AppLocalizations.of(context)!.localeName), x.amount),
            ]));

Future<void> openVat(BuildContext context, Statements s, String currency) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return _push(
      context,
      _PartsPage(title: l.accVat, span: s.span, currency: currency, parts: <(String, String, double)>[
        (Statements.vatSalesCode, l.accVatSales, s.vatOnSales),
        (Statements.vatPurchasesCode, l.accVatBuys, s.vatOnPurchases),
      ]));
}

class _PartsPage extends StatelessWidget {
  const _PartsPage({required this.title, required this.span, required this.currency, required this.parts});
  final String title;
  final Span span;
  final String currency;

  /// Code, name and amount.
  final List<(String, String, double)> parts;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: RqAppBar(title: title),
      body: ListView(padding: AppSpacing.page, children: <Widget>[
        Text(spanText(span), style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.md),
        if (parts.isEmpty)
          RqCard(child: Text(l.accNothing, style: AppTextStyles.body))
        else
          RowsCard(<Widget>[
            for (final (String code, String name, double amount) in parts)
              AmountRow(
                name: name,
                amount: formatMoney(amount, currencyCode: currency),
                color: accountsRed(context, amount),
                onTap: () => openLedger(context, code: code, name: name, span: span, currency: currency),
              ),
          ]),
        SizedBox(height: pageBottomPadding(context)),
      ]),
    );
  }
}

class LedgerPage extends StatelessWidget {
  const LedgerPage({required this.code, required this.name, required this.span, required this.currency, super.key});
  final String code;
  final String name;
  final Span span;
  final String currency;

  Future<void> _more(BuildContext context) async {
    final Failure? f = await context.read<LedgerCubit>().more();
    if (f != null && context.mounted) AppSnackbar.error(context, failureText(AppLocalizations.of(context)!, f));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    String money(double v) => formatMoney(v, currencyCode: currency);
    return BlocProvider<LedgerCubit>(
      create: (_) => getIt<LedgerCubit>(param1: code, param2: span)..load(),
      child: Builder(
        builder: (BuildContext context) => Scaffold(
          appBar: RqAppBar(title: name),
          body: LoadBody<LedgerCubit, LedgerView>(
            errorTitle: l.accError,
            slivers: (LedgerView v) => <Widget>[
              pageBox(Text(spanText(span), style: AppTextStyles.body)),
              if (v.rows.isEmpty)
                pageBox(RqEmptyState(icon: Icons.receipt_long_outlined, title: l.accNoMoves))
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                  sliver: SliverList.separated(
                    itemCount: v.rows.length,
                    separatorBuilder: (_, __) => const RqRowDivider(startInset: AppSpacing.lg),
                    itemBuilder: (BuildContext context, int i) {
                      final LedgerRow r = v.rows[i];
                      return AmountRow(
                        name: isolateText(r.memo),
                        hint: '${formatDate(r.day)} · ${l.accNo} ${r.number}',
                        amount: money(r.amount),
                        amountHint: l.accBalanceIs(money(r.balance)),
                        color: accountsRed(context, r.amount),
                        onTap: () => showEntryById(context, r.entryId, r.number, r.day, currency: currency),
                      );
                    },
                  ),
                ),
              if (v.hasMore)
                pageBox(MoreButton(shown: v.rows.length, total: v.total, busy: v.busy, onTap: () => _more(context))),
            ],
          ),
        ),
      ),
    );
  }
}

/// "50 of 320" and the button for the next ones.
class MoreButton extends StatelessWidget {
  const MoreButton({required this.shown, required this.total, required this.busy, required this.onTap, super.key});
  final int shown;
  final int total;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(children: <Widget>[
      Text(l.accShown(formatNumber(shown), formatNumber(total)), style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppSpacing.sm),
      RqButton.secondary(label: l.accMore, loading: busy, onPressed: busy ? null : onTap),
    ]);
  }
}
