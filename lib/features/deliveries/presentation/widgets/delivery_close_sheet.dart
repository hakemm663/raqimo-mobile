import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/number_input.dart';
import '../../../../l10n/app_localizations.dart';

/// How a delivery ended: who received it or why it failed, and the cash the
/// customer handed over (null when nothing was written).
typedef DeliveryClose = ({String note, double? cash});

/// Asks who received it ([ok]) or why it failed. The note may be empty when
/// [ok]; null when the person went back.
Future<DeliveryClose?> showDeliveryCloseSheet(BuildContext context, {required bool ok, required String currency}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<DeliveryClose>(
    context: context,
    title: ok ? l.deliveriesConfirmDelivery : l.deliveriesWhyFailed,
    builder: (_) => _CloseForm(ok: ok, currency: currency),
  );
}

class _CloseForm extends StatefulWidget {
  const _CloseForm({required this.ok, required this.currency});
  final bool ok;
  final String currency;

  @override
  State<_CloseForm> createState() => _CloseFormState();
}

class _CloseFormState extends State<_CloseForm> {
  final TextEditingController _note = TextEditingController();
  final TextEditingController _cash = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    _cash.dispose();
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
      if (widget.ok) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        RqMoneyField(
          controller: _cash,
          currency: widget.currency,
          label: l.deliveriesCashCollected,
          hint: l.deliveriesCashHint,
        ),
      ],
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
              onPressed: !widget.ok && v.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop<DeliveryClose>(
                      context, (note: v.text.trim(), cash: widget.ok ? numberOf(_cash) : null)),
            ),
          ),
        ),
      ]),
    ]);
  }
}
