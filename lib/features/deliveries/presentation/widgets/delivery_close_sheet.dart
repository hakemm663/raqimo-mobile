import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// Asks who received it ([ok]) or why it failed. Returns the note (may be empty
/// when [ok]), or null when the person went back.
Future<String?> showDeliveryCloseSheet(BuildContext context, {required bool ok}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<String>(
    context: context,
    title: ok ? l.deliveriesConfirmDelivery : l.deliveriesWhyFailed,
    builder: (_) => _CloseForm(ok: ok),
  );
}

class _CloseForm extends StatefulWidget {
  const _CloseForm({required this.ok});
  final bool ok;

  @override
  State<_CloseForm> createState() => _CloseFormState();
}

class _CloseFormState extends State<_CloseForm> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqField(
        controller: _note,
        label: widget.ok ? l.deliveriesWhoReceived : l.deliveriesFailedHint,
        maxLines: 3,
      ),
      const SizedBox(height: AppSpacing.lg),
      Row(children: <Widget>[
        Expanded(child: RqButton.ghost(label: l.deliveriesBack, onPressed: () => Navigator.pop(context))),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _note,
            // The business must hear why it failed, so a reason is required.
            builder: (_, TextEditingValue v, __) => RqButton.primary(
              label: widget.ok ? l.deliveriesDelivered : l.deliveriesReport,
              onPressed: !widget.ok && v.text.trim().isEmpty ? null : () => Navigator.pop(context, v.text.trim()),
            ),
          ),
        ),
      ]),
    ]);
  }
}
