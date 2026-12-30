import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/cart.dart' show money2;
import '../../domain/entities/pos_shift.dart';
import '../cubit/pos_shift_cubit.dart';
import 'till_parts.dart';

/// Count the drawer, then sell.
class OpenShiftView extends StatefulWidget {
  const OpenShiftView({required this.currency, super.key});
  final String currency;

  @override
  State<OpenShiftView> createState() => _OpenShiftViewState();
}

class _OpenShiftViewState extends State<OpenShiftView> {
  final TextEditingController _cash = TextEditingController();
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    setState(() => _busy = true);
    final Failure? f = await context.read<PosShiftCubit>().openShift(moneyOf(_cash) ?? 0);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failure = f;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return ListView(
      padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
      children: <Widget>[
        RqCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Row(children: <Widget>[
              const RqIconTile(icon: Icons.account_balance_wallet_outlined, color: AppColors.brandTeal, size: 48),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                  Text(l.tillOpenTitle, style: AppTextStyles.title),
                  Text(l.tillOpenBody, style: AppTextStyles.caption.copyWith(color: softText(context))),
                ]),
              ),
            ]),
            const SizedBox(height: AppSpacing.lg),
            RqField(
              controller: _cash,
              label: '${l.tillCashNow} (${widget.currency})',
              hint: '0',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: moneyInput,
              onSubmitted: (_) => _open(),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_failure case final Failure f) RqInlineError(failureText(l, f)),
            RqButton.primary(label: l.tillOpenAction, loading: _busy, size: RqButtonSize.large, onPressed: _open),
          ]),
        ),
      ],
    );
  }
}

List<Widget> _money(AppLocalizations l, PosShift s, String Function(double) money) => <Widget>[
      AmountRow(l.tillSalesCount, formatNumber(s.salesCount)),
      AmountRow(l.posOpeningCash, money(s.openingCash)),
      AmountRow(l.tillCashSales, money(s.cashSales), color: AppColors.positive),
      for (final MapEntry<String, double> m in s.byMethod.entries)
        if (m.key != 'cash') AmountRow(methodLabel(l, m.key), money(m.value)),
      if (s.cashRefunds > 0) AmountRow(l.tillCashRefunds, '−${money(s.cashRefunds)}', color: AppColors.warning),
      if (s.otherRefunds > 0) AmountRow(l.tillOtherRefunds, '−${money(s.otherRefunds)}', color: AppColors.warning),
      AmountRow(l.tillExpected, money(s.expectedCash), strong: true),
    ];

/// How the counted cash compares with what the drawer should hold.
(String, Color) drawerDifference(AppLocalizations l, double d, String Function(double) money) => d == 0
    ? (l.tillMatches, AppColors.positive)
    : (d < 0 ? l.tillShort(money(-d)) : l.tillOver(money(d)), AppColors.negative);

/// The shift so far, and closing it with the counted cash.
class ShiftSheet extends StatefulWidget {
  const ShiftSheet({required this.shift, required this.cubit, required this.currency, super.key});
  final PosShift shift;
  final PosShiftCubit cubit;
  final String currency;

  @override
  State<ShiftSheet> createState() => _ShiftSheetState();
}

class _ShiftSheetState extends State<ShiftSheet> {
  final TextEditingController _counted = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _counted.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    final double? counted = moneyOf(_counted);
    if (counted == null) return;
    setState(() => _busy = true);
    final String notes = _notes.text.trim();
    final Failure? f = await widget.cubit.closeShift(counted, notes: notes.isEmpty ? null : notes);
    if (!mounted) return;
    if (f == null) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _busy = false;
        _failure = f;
      });
    }
  }

  String _m(double v) => formatMoney(v, currencyCode: widget.currency);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final double? counted = moneyOf(_counted);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      AmountRow(l.tillOpenedAt, formatDateTime(widget.shift.openedAt)),
      ..._money(l, widget.shift, _m),
      const SizedBox(height: AppSpacing.md),
      RqField(
        controller: _counted,
        label: '${l.tillCounted} (${widget.currency})',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: moneyInput,
        onChanged: (_) => setState(() {}),
      ),
      if (counted != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        () {
          final (String text, Color color) = drawerDifference(l, money2(counted - widget.shift.expectedCash), _m);
          return Text(text, style: AppTextStyles.bodyStrong.copyWith(color: color.ink(context)));
        }(),
      ],
      const SizedBox(height: AppSpacing.md),
      RqField(controller: _notes, label: l.posNotes, hint: l.tillNotesHint),
      const SizedBox(height: AppSpacing.lg),
      if (_failure case final Failure f) RqInlineError(failureText(l, f)),
      RqButton.primary(
          label: l.posCloseShift, size: RqButtonSize.large, loading: _busy, onPressed: counted == null ? null : _close),
    ]);
  }
}

/// What the closed shift came to.
class ShiftSummary extends StatelessWidget {
  const ShiftSummary({required this.shift, required this.currency, required this.onNew, super.key});
  final PosShift shift;
  final String currency;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    String m(double v) => formatMoney(v, currencyCode: currency);
    final double d = shift.difference ?? 0;
    final (String text, Color color) = drawerDifference(l, d, m);
    return ListView(
      padding: AppSpacing.page.copyWith(bottom: pageBottomPadding(context)),
      children: <Widget>[
        RqCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Row(children: <Widget>[
              const RqIconTile(icon: Icons.task_alt_rounded, color: AppColors.positive, size: 48),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(l.tillClosedTitle, style: AppTextStyles.title)),
            ]),
            const SizedBox(height: AppSpacing.md),
            ..._money(l, shift, m),
            AmountRow(l.tillCounted, m(shift.countedCash ?? 0)),
            const SizedBox(height: AppSpacing.sm),
            Text(text, style: AppTextStyles.bodyStrong.copyWith(color: color.ink(context))),
            if (d.abs() >= 1) Text(l.tillManagerTold, style: AppTextStyles.caption.copyWith(color: softText(context))),
            const SizedBox(height: AppSpacing.lg),
            RqButton.primary(label: l.tillNewShift, onPressed: onNew),
          ]),
        ),
      ],
    );
  }
}
