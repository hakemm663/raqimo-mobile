import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';
import '../cubit/accounts_cubits.dart';
import '../widgets/accounts_parts.dart';
import '../widgets/accounts_text.dart';
import '../widgets/web_row.dart';

/// What to look at before a month is closed, and every month so far.
class ClosingView extends StatelessWidget {
  const ClosingView(this.view, {super.key});
  final BooksView view;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final Books books = view.books;
    final DateTime to = books.monthToClose?.to ?? books.today!;
    return BlocProvider<ChecksCubit>(
      key: ValueKey<(DateTime, DateTime?)>((to, books.closedThrough)),
      create: (_) => getIt<ChecksCubit>(param1: to)..load(),
      child: LoadBody<ChecksCubit, Checks>(
        errorTitle: l.accError,
        slivers: (Checks c) => <Widget>[
          pageBox(_Checks(c, books)),
          pageBox(
            RqGroup(title: l.accMonths, children: <Widget>[
              for (final BookMonth m in books.months) _MonthRow(m, canOpen: view.isOwner),
            ]),
            top: AppSpacing.xl,
          ),
          pageBox(const AccountsWebRow(), top: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _MonthRow extends StatelessWidget {
  const _MonthRow(this.month, {required this.canOpen});
  final BookMonth month;
  final bool canOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String name = spanText(month.span);
    return RqListRow(
      title: name,
      showChevron: false,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
        RqStatusBadge(
          label: monthStateText(l, month.state),
          tone: switch (month.state) {
            MonthState.closed => RqStatusTone.positive,
            MonthState.ready => RqStatusTone.info,
            _ => RqStatusTone.neutral,
          },
        ),
        if (canOpen && month.state == MonthState.closed)
          IconButton(
            tooltip: l.accReopen(name),
            icon: const Icon(Icons.lock_open_rounded, size: 20),
            onPressed: () => RqSheet.show<void>(
              context: context,
              title: l.accReopen(name),
              builder: (_) => _ReopenForm(month.span.from, context.read<BooksCubit>(), context),
            ),
          ),
      ]),
    );
  }
}

class _Checks extends StatefulWidget {
  const _Checks(this.checks, this.books);
  final Checks checks;
  final Books books;
  @override
  State<_Checks> createState() => _ChecksState();
}

class _ChecksState extends State<_Checks> {
  bool _busy = false;
  Failure? _failure;

  Future<void> _close(String name, DateTime month) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool? yes = await RqDialog.confirm(
      context: context,
      title: l.accCloseAsk(name),
      message: l.accCloseWhat,
      confirmLabel: l.accClose(name),
      cancelLabel: l.cancel,
    );
    if (yes != true || !mounted) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final BooksCubit cubit = context.read<BooksCubit>();
    // The card is built anew once the month is closed; the navigator stays.
    final NavigatorState navigator = Navigator.of(context);
    final Failure? f = await cubit.closeMonth(month);
    if (f == null && navigator.mounted) AppSnackbar.success(navigator.context, l.accClosed(name));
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
    final Checks c = widget.checks;
    final Span? next = widget.books.monthToClose;
    final String name = next == null ? '' : spanText(next);
    String money(double v) => formatMoney(v, currencyCode: widget.books.currency);
    final TextStyle? soft = Theme.of(context).textTheme.bodySmall;
    return RqCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        _pad(Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Semantics(
              header: true,
              child: Text(next == null ? l.accNoClose : l.accBeforeClose(name), style: AppTextStyles.title)),
          const SizedBox(height: AppSpacing.lg),
          Text(l.accByRaqimoChecks, style: soft),
          for (final (bool good, String text) in <(bool, String)>[
            (c.balanced, c.balanced ? l.accOkBalance : l.accBadBalance),
            (c.problems == 0, c.problems == 0 ? l.accOkDocs : l.accBadDocs(formatNumber(c.problems))),
            (c.customersMatch, c.customersMatch ? l.accOkCustomers : l.accBadCustomers),
            (c.stockMatch, c.stockMatch ? l.accOkStock : l.accBadStock),
            if (c.productsWithoutCost > 0) (false, l.accNoCost(formatNumber(c.productsWithoutCost))),
            if (c.otherCurrency > 0) (false, l.accOtherCurrency(formatNumber(c.otherCurrency))),
          ]) ...<Widget>[const SizedBox(height: AppSpacing.sm), AccountsNote(text, good: good)],
          const SizedBox(height: AppSpacing.lg),
          Text(l.accByYouChecks, style: soft),
        ])),
        for (final (String label, double v) in <(String, double)>[
          (l.accCountCash, c.cash),
          (l.accLookBank, c.bank),
          if (c.wallets != 0) (l.accLookWallets, c.wallets),
          if (c.cards != 0) (l.accLookCards, c.cards),
          (l.accLookBills, c.billsUnpaid),
          (c.vatToPay < 0 ? l.accVatBack : l.accVatPay, c.vatToPay.abs()),
        ])
          AmountRow(name: label, amount: money(v), color: accountsRed(context, v)),
        if (!c.openingGiven && widget.books.closedThrough == null) _pad(Text(l.accNoOpening, style: soft)),
        if (next != null)
          _pad(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            const SizedBox(height: AppSpacing.md),
            if (_failure != null) RqInlineError(failureText(l, _failure!)),
            RqButton.primary(
              label: l.accClose(name),
              icon: Icons.lock_outline_rounded,
              loading: _busy,
              onPressed: _busy || !c.mayClose ? null : () => _close(name, next.from),
            ),
          ])),
      ]),
    );
  }

  Widget _pad(Widget child) => Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: child);
}

/// Only for the owner. The reason stays in the history.
class _ReopenForm extends StatefulWidget {
  const _ReopenForm(this.month, this.cubit, this.page);
  final DateTime month;
  final BooksCubit cubit;
  final BuildContext page;
  @override
  State<_ReopenForm> createState() => _ReopenFormState();
}

class _ReopenFormState extends State<_ReopenForm> {
  final TextEditingController _why = TextEditingController();
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _why.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? f = await widget.cubit.reopenMonth(widget.month, _why.text);
    if (!mounted) return;
    if (f != null) {
      return setState(() {
        _busy = false;
        _failure = f;
      });
    }
    final NavigatorState navigator = Navigator.of(context)..pop();
    AppSnackbar.success(navigator.context, l.accReopened);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final bool ready = _why.text.trim().length >= ReopenMonth.shortestReason;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      Text(l.accReopenWhat, style: AppTextStyles.body),
      const SizedBox(height: AppSpacing.lg),
      RqField(
        controller: _why,
        label: l.accWhy,
        inputFormatters: maxLength(300),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: AppSpacing.lg),
      if (_failure != null) RqInlineError(failureText(l, _failure!)),
      RqButton.primary(label: l.accReopenGo, loading: _busy, onPressed: _busy || !ready ? null : _go),
    ]);
  }
}
