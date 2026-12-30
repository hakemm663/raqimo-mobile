import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/purchasing.dart';

(String, RqStatusTone) purchaseStatusText(AppLocalizations l, PurchaseStatus s) => switch (s) {
      PurchaseStatus.draft => (l.poDraft, RqStatusTone.neutral),
      PurchaseStatus.approved => (l.poApproved, RqStatusTone.info),
      PurchaseStatus.sent => (l.poSent, RqStatusTone.info),
      PurchaseStatus.partReceived => (l.poPart, RqStatusTone.warning),
      PurchaseStatus.received => (l.poReceived, RqStatusTone.positive),
      PurchaseStatus.cancelled => (l.poCancelled, RqStatusTone.neutral),
    };

String supplierName(AppLocalizations l, PurchaseOrder o) =>
    o.supplierName == null ? l.poNoSupplier : isolateText(o.supplierName!);

/// Nobody reads "0.07 a day": slow things are told by the month.
String paceText(AppLocalizations l, double perDay) {
  if (perDay <= 0) return l.buyNoSales;
  if (perDay >= 1) return l.buyPerDay(formatNumber(perDay.round()));
  final int month = (perDay * 30).round();
  return l.buyPerMonth(formatNumber(month < 1 ? 1 : month));
}

/// What the supplier reads: how many of what, without prices.
String purchaseMessage(AppLocalizations l, PurchaseOrder o) => <String>[
      l.poMessage(o.number),
      for (final PurchaseLine i in o.lines) '${formatNumber(i.quantity)} × ${i.name}',
    ].join('\n');
