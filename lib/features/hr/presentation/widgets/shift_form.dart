import 'package:flutter/material.dart';
import '../../../../core/error/failure_text.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/shift.dart';
import '../../../../core/widgets/time_field.dart';

/// Sunday is 0, as the server counts. 1 January 2023 was a Sunday.
String shiftDayName(int day) => formatWeekday(DateTime(2023, 1, 1 + day));

/// Name, hours and days of a shift. Closes when the server has saved it.
class ShiftForm extends StatefulWidget {
  const ShiftForm({required this.onSave, this.shift, super.key});
  final Shift? shift;
  final Future<Failure?> Function(Shift shift) onSave;

  @override
  State<ShiftForm> createState() => _ShiftFormState();
}

class _ShiftFormState extends State<ShiftForm> {
  late final TextEditingController _name = TextEditingController(text: widget.shift?.name);
  late final TextEditingController _grace = TextEditingController(text: '${widget.shift?.graceMinutes ?? 10}');
  late String _start = widget.shift?.start ?? '09:00';
  late String _end = widget.shift?.end ?? '17:00';
  late Set<int> _days = widget.shift?.workDays ?? const <int>{0, 1, 2, 3, 4};
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _grace.dispose();
    super.dispose();
  }

  Shift get _shift => Shift(
        id: widget.shift?.id ?? '',
        name: _name.text.trim(),
        start: _start,
        end: _end,
        workDays: _days,
        graceMinutes: (int.tryParse(_grace.text) ?? 0).clamp(0, 240),
      );

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Failure? failure = await widget.onSave(_shift);
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final bool tall = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
      RqField(
        controller: _name,
        label: l.shiftName,
        hint: l.shiftNameHint,
        inputFormatters: maxLength(80),
        onChanged: (_) => setState(() {}),
      ),
      gap,
      // Side by side while the times fit; large text gets a line each.
      Flex(
        direction: tall ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: tall ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
        spacing: AppSpacing.md,
        children: <Widget>[
          for (final Widget field in <Widget>[
            TimeField(label: l.shiftStart, value: _start, onChanged: (String v) => setState(() => _start = v)),
            TimeField(label: l.shiftEnd, value: _end, onChanged: (String v) => setState(() => _end = v)),
          ])
            tall ? field : Expanded(child: field),
        ],
      ),
      if (_shift.overnight) ...<Widget>[
        const SizedBox(height: AppSpacing.xs),
        Text(l.shiftNextDay, style: small),
      ],
      gap,
      Text(l.shiftDays, style: small),
      const SizedBox(height: AppSpacing.xs),
      Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: <Widget>[
        for (int d = 0; d < 7; d++)
          RqChip(
            label: shiftDayName(d),
            selected: _days.contains(d),
            onTap: () => setState(() => _days = _days.contains(d) ? _days.difference(<int>{d}) : <int>{..._days, d}),
          ),
      ]),
      gap,
      RqField(
        controller: _grace,
        label: l.shiftGrace,
        keyboardType: TextInputType.number,
        inputFormatters: numberInput(decimals: 0),
      ),
      const SizedBox(height: AppSpacing.lg),
      if (_failure case final Failure f) RqInlineError(failureText(l, f)),
      RqButton.primary(
        label: l.save,
        loading: _busy,
        onPressed: _busy || _name.text.trim().isEmpty || _days.isEmpty ? null : _save,
      ),
    ]);
  }
}
