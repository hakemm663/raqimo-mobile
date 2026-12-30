import '../../../orders/domain/entities/order.dart' show OrderStatus;

/// A message that is more than words: a card of Instagram or Messenger.
sealed class ChatCard {
  const ChatCard();
}

enum AppointmentState { requested, confirmed, declined, cancelled }

/// Messenger tells everything about an appointment.
class AppointmentCard extends ChatCard {
  const AppointmentCard({required this.state, required this.start, this.end});
  final AppointmentState state;
  final DateTime start;
  final DateTime? end;
}

/// Instagram and Messenger say that a card came, never what is in it.
class HiddenCard extends ChatCard {
  const HiddenCard();
}

/// Taken back by the person who sent it.
class UnsentCard extends ChatCard {
  const UnsentCard();
}

class CardLine {
  const CardLine({required this.name, this.productId, this.quantity = 1, this.price, this.priceNow, this.image});
  final String? productId;
  final String name;
  final int quantity;

  /// One of them, when the card was made. Null when the shop shows no price.
  final double? price;

  /// The shop's price today, for a cart.
  final double? priceNow;
  final String? image;

  double? get total => price == null ? null : (price! * quantity * 100).round() / 100;
  bool get priceChanged => price != null && priceNow != null && price != priceNow;
}

/// Products we sent, side by side.
class ProductsCard extends ChatCard {
  const ProductsCard({required this.items, required this.currency, this.text});
  final List<CardLine> items;
  final String currency;
  final String? text;
}

/// What the customer put together in WhatsApp.
class CartCard extends ChatCard {
  const CartCard({required this.lines, required this.currency, this.total, this.note});
  final List<CardLine> lines;
  final String currency;
  final double? total;
  final String? note;
}

/// An order we sent, as it was at that moment.
class OrderCard extends ChatCard {
  const OrderCard(
      {required this.number,
      required this.status,
      required this.lines,
      required this.total,
      required this.currency,
      this.link});
  final String number;
  final OrderStatus status;
  final List<CardLine> lines;
  final double total;
  final String currency;

  /// The invoice.
  final String? link;
}

/// The product a customer writes about.
typedef AskedProduct = ({String name, double? price, String currency, String? image});

/// The number, ready for WhatsApp and a call, when [text] is a phone number and
/// nothing else. Egyptian numbers get their country code.
String? phoneIn(String? text) {
  const String arabic = '٠١٢٣٤٥٦٧٨٩';
  final String raw = (text ?? '').trim().replaceAllMapped(RegExp('[$arabic]'), (Match m) => '${arabic.indexOf(m[0]!)}');
  if (!RegExp(r'^\+?[\d\s()-]{10,20}$').hasMatch(raw)) return null;
  final String digits = raw.replaceAll(RegExp(r'\D'), '');
  if (RegExp(r'^01[0125]\d{8}$').hasMatch(digits)) return '20${digits.substring(1)}';
  if (RegExp(r'^201[0125]\d{8}$').hasMatch(digits)) return digits;
  return raw.startsWith('+') && digits.length >= 10 && digits.length <= 15 ? digits : null;
}

/// Meta does not let Raqimo answer this customer until its review is done. The
/// business itself still can, in Meta's own app.
bool blockedByMeta(String? error) => error?.contains('App Review') ?? false;
