/// wa.me deep links. Egyptian local numbers (01…) become 201…; anything else
/// keeps its digits. With no usable number, WhatsApp opens its contact picker.
Uri whatsAppUri(String text, {String? phone}) {
  String digits = (phone ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);
  if (digits.startsWith('01') && digits.length == 11) digits = '2$digits';
  final String target = digits.length >= 8 ? digits : '';
  return Uri.parse('https://wa.me/$target?text=${Uri.encodeComponent(text)}');
}
