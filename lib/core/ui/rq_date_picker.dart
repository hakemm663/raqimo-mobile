import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'rq_button.dart';
import 'rq_field.dart';
import 'rq_sheet.dart';

/// A date field. Tapping opens the native picker — a Cupertino wheel in a sheet
/// on iOS, the Material calendar on Android — chosen inside here. The selected
/// date is reported through [onChanged]; the field shows [valueLabel], which the
/// caller formats (date formatting is not done in Dart beyond the picker).
class RqDatePicker extends StatefulWidget {
  const RqDatePicker({
    required this.onChanged,
    this.valueLabel,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.label,
    this.hint,
    this.doneLabel = 'Done',
    this.enabled = true,
    super.key,
  });

  final ValueChanged<DateTime> onChanged;
  final String? valueLabel;
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? label;
  final String? hint;
  final String doneLabel;
  final bool enabled;

  @override
  State<RqDatePicker> createState() => _RqDatePickerState();
}

class _RqDatePickerState extends State<RqDatePicker> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.valueLabel ?? '');

  @override
  void didUpdateWidget(RqDatePicker old) {
    super.didUpdateWidget(old);
    final String text = widget.valueLabel ?? '';
    if (text != _controller.text) _controller.text = text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  DateTime get _first => widget.firstDate ?? DateTime(2000);
  DateTime get _last => widget.lastDate ?? DateTime(2100);

  Future<void> _open() async {
    FocusScope.of(context).unfocus();
    final bool cupertino = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;
    final DateTime initial = widget.initialDate ?? DateTime.now();

    if (cupertino) {
      DateTime temp = initial;
      final DateTime? picked = await RqSheet.show<DateTime>(
        context: context,
        title: widget.label,
        builder: (BuildContext ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              height: 216,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: initial,
                minimumDate: _first,
                maximumDate: _last,
                onDateTimeChanged: (DateTime d) => temp = d,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            RqButton.primary(
              label: widget.doneLabel,
              onPressed: () => Navigator.of(ctx).pop(temp),
            ),
          ],
        ),
      );
      if (picked != null) widget.onChanged(picked);
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _first,
      lastDate: _last,
    );
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return RqField(
      controller: _controller,
      label: widget.label,
      hint: widget.hint,
      enabled: widget.enabled,
      readOnly: true,
      onTap: widget.enabled ? _open : null,
      suffix: Icon(
        Icons.calendar_today_rounded,
        size: 18,
        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      ),
    );
  }
}
