import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'rq_field.dart';
import 'rq_list_row.dart';
import 'rq_sheet.dart';

/// One option in an [RqSelect].
class RqSelectOption<T> {
  const RqSelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// A dropdown-style picker shown as a field. Tapping opens a native sheet of
/// options (via [RqSheet]); the chosen value is reported through [onChanged].
/// The display controller is owned internally and disposed correctly.
class RqSelect<T> extends StatefulWidget {
  const RqSelect({
    required this.options,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.sheetTitle,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  final List<RqSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final T? value;
  final String? label;
  final String? hint;
  final String? sheetTitle;
  final String? errorText;
  final bool enabled;

  @override
  State<RqSelect<T>> createState() => _RqSelectState<T>();
}

class _RqSelectState<T> extends State<RqSelect<T>> {
  late final TextEditingController _controller =
      TextEditingController(text: _labelFor(widget.value));

  String _labelFor(T? value) {
    for (final RqSelectOption<T> o in widget.options) {
      if (o.value == value) return o.label;
    }
    return '';
  }

  @override
  void didUpdateWidget(RqSelect<T> old) {
    super.didUpdateWidget(old);
    final String text = _labelFor(widget.value);
    if (text != _controller.text) _controller.text = text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    FocusScope.of(context).unfocus();
    final T? picked = await RqSheet.show<T>(
      context: context,
      title: widget.sheetTitle ?? widget.label,
      contentPadding: RqSheet.listPadding,
      builder: (BuildContext ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final RqSelectOption<T> o in widget.options)
            RqListRow(
              title: o.label,
              showChevron: false,
              trailing: o.value == widget.value
                  ? const Icon(Icons.check_rounded, color: AppColors.brand)
                  : null,
              onTap: () => Navigator.of(ctx).pop(o.value),
            ),
        ],
      ),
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
      errorText: widget.errorText,
      enabled: widget.enabled,
      readOnly: true,
      onTap: widget.enabled ? _open : null,
      suffix: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      ),
    );
  }
}
