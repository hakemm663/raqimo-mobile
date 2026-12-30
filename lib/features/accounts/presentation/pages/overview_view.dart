import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/accounts.dart';
import '../../domain/accounts_usecases.dart';
import '../../domain/statement_table.dart';
import '../cubit/accounts_cubits.dart';
import '../widgets/accounts_parts.dart';
import 'ledger_page.dart';

/// Did the business earn or lose, and why. Every number opens.
class OverviewView extends StatelessWidget {
  const OverviewView({required this.onReport, super.key});
  final ValueChanged<ReportId> onReport;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return LoadBody<StatementsCubit, StatementsAnswer>(
        errorTitle: l.accError, slivers: (StatementsAnswer a) => _parts(context, l, a.statements));
  }

  List<Widget> _parts(BuildContext context, AppLocalizations l, Statements s) {
    final String currency = context.read<StatementsCubit>().books.currency;
    String money(double v) => formatMoney(v, currencyCode: currency);
    final double net = s.net.amount;
    final double? change = s.change;
    void ledger(String code, String name) =>
        openLedger(context, code: code, name: name, span: s.span, currency: currency);
    void lines(String title, List<AccountLine> of) =>
        openLines(context, title: title, lines: of, span: s.span, currency: currency);
    final List<Widget> facts = <Widget>[
      RqStatCard(
          label: l.accMoney,
          value: money(s.cashEnd),
          icon: Icons.account_balance_outlined,
          iconColor: AppColors.brandTeal,
          onTap: () => lines(l.accMoney, s.money)),
      RqStatCard(
          label: l.accCustomers,
          value: money(s.customersOwe),
          icon: Icons.group_outlined,
          onTap: () => ledger(Statements.customersCode, l.accCustomers)),
      RqStatCard(
          label: l.accSuppliers,
          value: money(s.suppliers),
          icon: Icons.local_shipping_outlined,
          iconColor: AppColors.warning,
          onTap: () => ledger(Statements.suppliersCode, l.accSuppliers)),
      RqStatCard(
          label: s.vatToPay < 0 ? l.accVatBack : l.accVatPay,
          value: money(s.vatToPay.abs()),
          icon: Icons.receipt_outlined,
          iconColor: AppColors.warning,
          onTap: () => openVat(context, s, currency)),
    ];
    final bool wide = MediaQuery.sizeOf(context).width >= 700;
    final bool large = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    final int across = wide ? 4 : (large ? 1 : 2);
    return <Widget>[
      pageBox(RqHeroCard(
        label: net < 0 ? l.accLossNow : l.accProfitNow,
        amount: money(net),
        onTap: () => onReport(ReportId.profit),
        child: change == null || change == 0
            ? null
            : Text(change > 0 ? l.accBetter(money(change)) : l.accWorse(money(-change)),
                style: AppTextStyles.body.copyWith(color: Colors.white)),
      )),
      pageBox(
        RqCard(
          child: s.empty
              ? Text(l.accNothing, style: AppTextStyles.body)
              : Column(children: <Widget>[
                  for (final _Bar b in _bars(l, s, lines)) b.build(context, money),
                ]),
        ),
      ),
      for (int i = 0; i < facts.length; i += across)
        pageBox(
          top: i == 0 ? AppSpacing.md : AppSpacing.sm,
          across == 1
              ? facts[i]
              : IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
                    for (int k = i; k < i + across; k++) ...<Widget>[
                      if (k > i) const SizedBox(width: AppSpacing.sm),
                      Expanded(child: facts[k]),
                    ],
                  ]),
                ),
        ),
      if (s.suppliersOld > 0) pageBox(AccountsNote(l.accSuppliersOld(money(s.suppliersOld)), good: false)),
      pageBox(AccountsNote(s.balanced ? l.accFine : l.accNotFine, good: s.balanced)),
    ];
  }

  /// Each bar starts where the one before it left the money.
  List<_Bar> _bars(AppLocalizations l, Statements s, void Function(String, List<AccountLine>) open) {
    final double income = s.income.sum.amount;
    final double goods = s.goods.sum.amount;
    final double out = s.expenses.sum.amount;
    final double top = math.max(math.max(income, goods + out), 1);
    return <_Bar>[
      _Bar(l.accRowIncome, income, 0, top, AppColors.moneyIn, () => open(l.accRowIncome, s.income.lines)),
      if (goods != 0)
        _Bar(l.accRowGoods, -goods, income - goods, top, AppColors.negative, () => open(l.accRowGoods, s.goods.lines)),
      _Bar(l.accRowExpenses, -out, income - goods - out, top, AppColors.negative,
          () => open(l.accRowExpenses, s.expenses.lines)),
    ];
  }
}

class _Bar {
  const _Bar(this.name, this.value, this.from, this.top, this.color, this.onTap);
  final String name;
  final double value;
  final double from;
  final double top;
  final Color color;
  final VoidCallback onTap;

  Widget build(BuildContext context, String Function(double) money) {
    final double size = (value.abs() / top).clamp(value == 0 ? 0 : 0.01, 1);
    final double start = (from / top).clamp(0, 1 - size);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: value == 0 ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(children: <Widget>[
            Row(children: <Widget>[
              Expanded(child: Text(name, style: AppTextStyles.body)),
              const SizedBox(width: AppSpacing.sm),
              Text(money(value + 0.0), style: AppTextStyles.bodyStrong.copyWith(color: accountsRed(context, value))),
            ]),
            const SizedBox(height: AppSpacing.sm),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: SizedBox(
                  height: 10,
                  child: LayoutBuilder(
                    builder: (_, BoxConstraints box) => Stack(children: <Widget>[
                      Positioned.fill(child: ColoredBox(color: color.withValues(alpha: 0.12))),
                      PositionedDirectional(
                        start: start * box.maxWidth,
                        width: size * box.maxWidth,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                            decoration:
                                BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.pill))),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
