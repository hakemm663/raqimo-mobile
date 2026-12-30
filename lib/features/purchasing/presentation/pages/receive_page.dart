import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/state/load_cubit.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/utils/send_once.dart';
import '../../../../core/widgets/load_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/purchasing.dart';
import '../cubit/purchasing_cubits.dart';
import '../widgets/count_field.dart';

/// Counts what came off the truck, with one hand. It starts with "everything is
/// here and good", so most deliveries are one tap. Pops with what the server says.
class ReceivePage extends StatelessWidget {
  const ReceivePage({required this.orderId, super.key});
  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<ReceiveCubit>(
        create: (_) => getIt<ReceiveCubit>(param1: orderId)..load(),
        child: const _View(),
      );
}

class _Count {
  _Count(this.line) : good = TextEditingController(text: CountField.write(line.left));
  final PurchaseLine line;
  final TextEditingController good;
  final TextEditingController bad = TextEditingController(text: '0');
  DateTime? expiry;

  double get goodCount => numberOf(good) ?? 0;
  double get badCount => numberOf(bad) ?? 0;

  void dispose() {
    good.dispose();
    bad.dispose();
  }
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  List<_Count>? _counts;
  bool _saving = false;
  bool _tried = false;

  /// The server asked for a date that the phone did not know about.
  bool _askExpiry = false;
  String? _error;

  @override
  void dispose() {
    _counts?.forEach((_Count c) => c.dispose());
    super.dispose();
  }

  bool _wantsExpiry(ReceiveView v, _Count c) =>
      c.goodCount > 0 && c.line.productId != null && (_askExpiry || v.needExpiry.contains(c.line.productId));

  Future<void> _save(ReceiveView v) async {
    final AppLocalizations l = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    final List<_Count> counts = _counts!;
    setState(() {
      _tried = true;
      _error = null;
    });
    if (counts.any((_Count c) => c.goodCount > c.line.left || (_wantsExpiry(v, c) && c.expiry == null))) return;
    final List<ReceiveLine> lines = <ReceiveLine>[
      for (final _Count c in counts)
        ReceiveLine(itemId: c.line.id, good: c.goodCount, bad: c.badCount, expiry: c.goodCount > 0 ? c.expiry : null),
    ];
    if (lines.every((ReceiveLine x) => x.isEmpty)) return setState(() => _error = l.rcvEmpty);
    setState(() => _saving = true);
    final Either<Failure, Received> r = await context.read<ReceiveCubit>().save(lines);
    if (!mounted) return;
    r.fold(
      (Failure f) => setState(() {
        _saving = false;
        if (f case ServerFailure(code: 'batch_expiry_required')) _askExpiry = true;
        _error = SendOnce.mayHaveArrived(f) ? l.rcvUnclear : failureText(l, f);
      }),
      (Received x) => Navigator.of(context).pop(x),
    );
  }

  /// Ten came and two are broken: then eight are good.
  void _badChanged(_Count c) {
    final double most = c.line.left - c.badCount;
    if (c.goodCount > most && c.badCount <= c.line.left) c.good.text = CountField.write(most);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final ReceiveView? v = context.select(
        (ReceiveCubit c) => switch (c.state) { LoadDone<ReceiveView>(:final ReceiveView data) => data, _ => null });
    if (v != null) {
      _counts ??= <_Count>[
        for (final PurchaseLine i in v.order.lines)
          if (i.left > 0) _Count(i),
      ];
    }
    final double good = _counts?.fold<double>(0, (double s, _Count c) => s + c.goodCount) ?? 0;
    final double bad = _counts?.fold<double>(0, (double s, _Count c) => s + c.badCount) ?? 0;
    return Scaffold(
      appBar: RqAppBar(title: l.rcvTitle),
      bottomNavigationBar: v == null
          ? null
          : RqActionBar(
              primary: RqButton.primary(
                label: good == 0 && bad > 0 ? l.rcvSaveBad : l.rcvSave(formatNumber(good)),
                loading: _saving,
                onPressed: _saving
                    ? null
                    : () {
                        HapticFeedback.lightImpact();
                        _save(v);
                      },
              ),
            ),
      body: LoadBody<ReceiveCubit, ReceiveView>(errorTitle: l.poOpenError, slivers: _slivers),
    );
  }

  List<Widget> _slivers(ReceiveView v) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    return <Widget>[
      pageBox(Text(l.rcvHint, style: small)),
      if (_error != null) pageBox(RqInlineError(_error!)),
      for (final _Count c in _counts!)
        pageBox(RqCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
            Text(isolateText(c.line.name), style: AppTextStyles.bodyStrong),
            Text(l.rcvExpected(formatNumber(c.line.left)), style: small),
            const SizedBox(height: AppSpacing.md),
            CountField(
              label: l.rcvGood,
              controller: c.good,
              max: c.line.left,
              enabled: !_saving,
              onChanged: () => setState(() {}),
            ),
            if (c.goodCount > c.line.left) RqInlineError(l.rcvTooMany),
            const SizedBox(height: AppSpacing.md),
            CountField(label: l.rcvBad, controller: c.bad, enabled: !_saving, onChanged: () => _badChanged(c)),
            if (_wantsExpiry(v, c)) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              RqDatePicker(
                label: l.rcvExpiry,
                valueLabel: c.expiry == null ? null : formatDate(c.expiry!),
                initialDate: c.expiry,
                firstDate: DateUtils.dateOnly(DateTime.now()),
                doneLabel: l.done,
                onChanged: (DateTime d) => setState(() => c.expiry = d),
              ),
              if (_tried && c.expiry == null) RqInlineError(l.rcvExpiryNeeded),
            ],
          ]),
        )),
    ];
  }
}
