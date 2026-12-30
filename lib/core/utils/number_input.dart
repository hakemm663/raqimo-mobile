import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show TextEditingController;

/// Digits and one decimal point. Arabic keyboards type their own digits, so
/// they become Western ones as the person types.
List<TextInputFormatter> numberInput({int decimals = 2}) => <TextInputFormatter>[
      TextInputFormatter.withFunction((_, TextEditingValue v) {
        final String text = plainNumber(v.text);
        return text == v.text
            ? v
            : TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
      }),
      FilteringTextInputFormatter.allow(RegExp('^\\d*\\.?\\d{0,$decimals}')),
    ];

/// Western digits without thousands separators. A comma is a separator in a
/// pasted "12,500.5" or "12,500", and the decimal point some keyboards type.
String plainNumber(String text) {
  final String s = text
      .replaceAllMapped(RegExp('[٠-٩]'), (Match m) => '${m[0]!.codeUnitAt(0) - 0x660}')
      .replaceAll('٫', '.')
      .replaceAll('٬', ',');
  final bool groups = s.contains('.') || RegExp(r'^\d{1,3}(,\d{3})+$').hasMatch(s);
  return s.replaceAll(',', groups ? '' : '.');
}

/// Null while the field is empty or not a number.
List<TextInputFormatter> maxLength(int n) => <TextInputFormatter>[LengthLimitingTextInputFormatter(n)];

double? numberOf(TextEditingController c) => double.tryParse(c.text.trim());
