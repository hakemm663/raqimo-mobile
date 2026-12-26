import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';
import '../ui/ui.dart';
import '../utils/money_formatter.dart';
import '../utils/number_input.dart';

/// One line of an invoice or a proposal, as a person types it.
typedef LineValue = ({String what, double quantity, double price});

/// The line to keep, or null inside: take it off.
typedef LineAnswer = ({LineValue? line});

/// A number the way a person writes it: 2, not 2.0.
String plainText(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

/// Asks for a new line, or for changes to [old]. Null when closed.
Future<LineAnswer?> showLineForm(BuildContext context, {required String currency, LineValue? old}) {
  final AppLocalizations l = AppLocalizations.of(context)!;
  return RqSheet.show<LineAnswer>(
    context: context,
    title: old == null ? l.propOwnLine : l.propLine,
    builder: (_) => _LineForm(old, currency: currency),
  );
}

class _LineForm extends StatefulWidget {
  const _LineForm(this.old, {required this.currency});
  final LineValue? old;
  final String currency;

  @override
  State<_LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<_LineForm> {
  late final TextEditingController _what = TextEditingController(text: widget.old?.what);
  late final TextEditingController _quantity = TextEditingController(text: plainText(widget.old?.quantity ?? 1));
  late final TextEditingController _price =
      TextEditingController(text: widget.old == null ? null : plainText(widget.old!.price));

  @override
  void dispose() {
    _what.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  void _changed(String _) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context)!;
    final String what = _what.text.trim();
    final double quantity = numberOf(_quantity) ?? 0;
    final double? price = numberOf(_price);
    final bool ready = what.isNotEmpty && quantity > 0 && price != null;
    const SizedBox gap = SizedBox(height: AppSpacing.md);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: <Widget>[
      RqField(controller: _what, label: l.propLineWhat, hint: l.itemDescriptionHint, onChanged: _changed),
      gap,
      RqField(
        controller: _quantity,
        label: l.propLineQty,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: numberInput(decimals: 3),
        onChanged: _changed,
      ),
      gap,
      RqMoneyField(controller: _price, label: l.propLinePrice, currency: widget.currency, onChanged: _changed),
      const SizedBox(height: AppSpacing.lg),
      RqButton.primary(
        label: ready ? '${l.save} · ${formatMoney(quantity * price, currencyCode: widget.currency)}' : l.save,
        onPressed: ready
            ? () => Navigator.of(context).pop<LineAnswer>((line: (what: what, quantity: quantity, price: price)))
            : null,
      ),
      if (widget.old != null)
        RqButton.ghost(
          label: l.propLineRemove,
          onPressed: () => Navigator.of(context).pop<LineAnswer>((line: null)),
        ),
    ]);
  }
}
