import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/entities/invoice_schedule.dart';
import '../cubit/invoice_schedule_cubits.dart';

String repeatEveryText(AppLocalizations l, RepeatEvery e, [int interval = 1]) {
  final String every = switch (e) {
    RepeatEvery.weekly => l.costsWeekly,
    RepeatEvery.monthly => l.costsMonthly,
    RepeatEvery.quarterly => l.costsQuarterly,
    RepeatEvery.yearly => l.costsYearly,
  };
  return interval == 1 ? every : l.schedEveryN(every, formatNumber(interval));
}

Future<void> repeatInvoice(BuildContext context, Invoice invoice) async {
  final AppLocalizations l = AppLocalizations.of(context)!;
  final DateTime? first = await RqSheet.show<DateTime>(
    context: context,
    title: l.schedRepeat,
    builder: (_) => BlocProvider<RepeatInvoiceCubit>(
      create: (_) => getIt<RepeatInvoiceCubit>(),
      child: RepeatInvoiceForm(invoice),
    ),
  );
  if (first != null && context.mounted) AppSnackbar.success(context, l.schedSaved(formatDate(first)));
}

@visibleForTesting
class RepeatInvoiceForm extends StatefulWidget {
  const RepeatInvoiceForm(this.invoice, {super.key});
  final Invoice invoice;

  @override
  State<RepeatInvoiceForm> createState() => _RepeatInvoiceFormState();
}

class _RepeatInvoiceFormState extends State<RepeatInvoiceForm> {
  late final TextEditingController _name = TextEditingController(text: widget.invoice.customer?.name);
  late DateTime _start = firstRepeat(widget.invoice.issueDate, DateTime.now());
  late int _due = switch (widget.invoice.dueDate) {
    final DateTime d =>
      DateUtils.dateOnly(d).difference(DateUtils.dateOnly(widget.invoice.issueDate)).inDays.clamp(0, 365),
    null => 14,
  };
  RepeatEvery _every = RepeatEvery.monthly;
  DateTime? _end;
  bool _draft = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    return BlocConsumer<RepeatInvoiceCubit, RepeatState>(
      listener: (BuildContext context, RepeatState s) {
        if (s case RepeatDone(:final DateTime first)) Navigator.of(context).pop(first);
      },
      builder: (BuildContext context, RepeatState s) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l.schedSame(isolateText(widget.invoice.invoiceNumber),
                formatMoney(widget.invoice.total, currencyCode: widget.invoice.currency)),
            style: small,
          ),
          gap,
          RqField(
            controller: _name,
            label: l.schedName,
            hint: l.schedNameHint,
            inputFormatters: maxLength(120),
            onChanged: (_) => setState(() {}),
          ),
          gap,
          RqSelect<RepeatEvery>(
            label: l.costsHow,
            sheetTitle: l.costsHow,
            value: _every,
            options: <RqSelectOption<RepeatEvery>>[
              for (final RepeatEvery e in RepeatEvery.values)
                RqSelectOption<RepeatEvery>(value: e, label: repeatEveryText(l, e)),
            ],
            onChanged: (RepeatEvery v) => setState(() => _every = v),
          ),
          gap,
          RqDatePicker(
            label: l.schedFirst,
            valueLabel: formatDate(_start),
            initialDate: _start,
            firstDate: today,
            lastDate: DateTime(today.year + 5),
            doneLabel: l.done,
            onChanged: (DateTime d) => setState(() {
              _start = DateUtils.dateOnly(d);
              if (_end?.isBefore(_start) ?? false) _end = null;
            }),
          ),
          gap,
          RqDatePicker(
            label: l.schedLast,
            valueLabel: _end == null ? null : formatDate(_end!),
            initialDate: _end ?? _start,
            firstDate: _start,
            lastDate: DateTime(today.year + 20),
            doneLabel: l.done,
            onChanged: (DateTime d) => setState(() => _end = DateUtils.dateOnly(d)),
          ),
          gap,
          RqSelect<int>(
            label: l.schedDue,
            sheetTitle: l.schedDue,
            value: _due,
            options: <RqSelectOption<int>>[
              for (final int d in <int>{0, 7, 14, 30, _due}.toList()..sort())
                RqSelectOption<int>(value: d, label: d == 0 ? l.schedDueSame : l.schedDueDays(d)),
            ],
            onChanged: (int v) => setState(() => _due = v),
          ),
          gap,
          MergeSemantics(
            child: Row(children: <Widget>[
              Expanded(child: Text(l.schedDraft, style: AppTextStyles.body)),
              Switch.adaptive(
                value: _draft,
                activeTrackColor: AppColors.positive,
                onChanged: (bool v) => setState(() => _draft = v),
              ),
            ]),
          ),
          gap,
          Text(l.schedNotSent, style: small),
          const SizedBox(height: AppSpacing.lg),
          if (s case RepeatReady(:final Failure failure?))
            RqInlineError(failure is NetworkFailure ? l.schedNoAnswer : failureText(l, failure)),
          RqButton.primary(
            label: l.schedRepeat,
            loading: s is RepeatSaving,
            onPressed: _name.text.trim().isEmpty || s is! RepeatReady
                ? null
                : () => context.read<RepeatInvoiceCubit>().save(
                      widget.invoice,
                      (name: _name.text, every: _every, start: _start, end: _end, draftFirst: _draft, dueDays: _due),
                    ),
          ),
        ],
      ),
    );
  }
}
