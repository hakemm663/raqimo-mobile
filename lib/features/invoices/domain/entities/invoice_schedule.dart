import 'invoice.dart';
import 'invoice_item.dart';
import 'invoice_line_item.dart';
import 'invoice_status.dart';

enum RepeatEvery { weekly, monthly, quarterly, yearly }

enum ScheduleStatus { active, paused, ended }

/// An invoice the server makes again and again, on its day.
class InvoiceSchedule {
  const InvoiceSchedule({
    required this.id,
    required this.name,
    required this.every,
    required this.interval,
    required this.start,
    required this.next,
    required this.status,
    required this.made,
    required this.draftFirst,
    required this.dueDays,
    this.customerName,
    this.end,
    this.failed = false,
    this.items = const <InvoiceLineItem>[],
    this.invoices = const <ScheduledInvoice>[],
  });

  final String id;
  final String name;
  final RepeatEvery every;

  /// Every [interval] weeks, months and so on. 1 on everything the app makes.
  final int interval;
  final DateTime start;
  final DateTime next;
  final DateTime? end;
  final ScheduleStatus status;

  /// How many times its day has come.
  final int made;

  /// A person checks each one before it counts.
  final bool draftFirst;
  final int dueDays;
  final String? customerName;

  /// The server could not make the last one; it tries again every day.
  final bool failed;
  final List<InvoiceLineItem> items;

  /// Made so far, newest first. Only when one schedule is opened.
  final List<ScheduledInvoice> invoices;
}

typedef ScheduledInvoice = ({
  String id,
  String number,
  InvoiceStatus status,
  double total,
  String currency,
  DateTime issued,
});

/// The part of a schedule a person decides.
typedef ScheduleTerms = ({String name, RepeatEvery every, DateTime start, DateTime? end, bool draftFirst, int dueDays});

/// The next day this invoice would come again: its own day, one month on, never
/// before today. The 31st becomes the last day of a shorter month.
DateTime firstRepeat(DateTime issued, DateTime today) {
  final DateTime floor = DateTime(today.year, today.month, today.day);
  for (int k = 1;; k++) {
    final int last = DateTime(issued.year, issued.month + k + 1, 0).day;
    final DateTime d = DateTime(issued.year, issued.month + k, issued.day > last ? last : issued.day);
    if (!d.isBefore(floor)) return d;
  }
}

/// An invoice can come again when the server knows whom and what it is for.
bool canRepeat(Invoice i) => i.status != InvoiceStatus.voided && i.customer != null && i.items.isNotEmpty;

/// The lines as they are sent for a schedule. The link to the product stays.
List<InvoiceLineItem> linesOf(Invoice i) => <InvoiceLineItem>[
      for (final InvoiceItem x in i.items)
        InvoiceLineItem(
          productId: x.productId,
          description: x.description,
          descriptionAr: x.descriptionAr,
          quantity: x.quantity,
          unitPrice: x.unitPrice,
        ),
    ];
