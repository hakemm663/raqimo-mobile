import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';

/// A time of day as the server keeps it, "HH:mm": the wheel on iPhone, the
/// clock on Android.
class TimeField extends StatefulWidget {
  const TimeField({required this.label, required this.value, required this.onChanged, super.key});
  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<TimeField> {
  late final TextEditingController _text = TextEditingController(text: formatClock(widget.value));

  @override
  void didUpdateWidget(TimeField old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _text.text = formatClock(widget.value);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    FocusScope.of(context).unfocus();
    final List<int> parts = widget.value.split(':').map(int.parse).toList();
    TimeOfDay time = TimeOfDay(hour: parts[0], minute: parts[1]);
    final TimeOfDay? picked = Theme.of(context).platform != TargetPlatform.iOS
        ? await showTimePicker(context: context, initialTime: time)
        : await RqSheet.show<TimeOfDay>(
            context: context,
            title: widget.label,
            builder: (BuildContext ctx) => Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              SizedBox(
                height: 216,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: DateTime(2000, 1, 1, time.hour, time.minute),
                  onDateTimeChanged: (DateTime d) => time = TimeOfDay.fromDateTime(d),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              RqButton.primary(label: AppLocalizations.of(ctx)!.close, onPressed: () => Navigator.of(ctx).pop(time)),
            ]),
          );
    if (picked == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    widget.onChanged('${two(picked.hour)}:${two(picked.minute)}');
  }

  @override
  Widget build(BuildContext context) => RqField(
        controller: _text,
        label: widget.label,
        readOnly: true,
        onTap: _open,
        suffix: const Icon(Icons.schedule_rounded, size: 18),
      );
}
