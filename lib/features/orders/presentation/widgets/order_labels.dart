import 'package:flutter/material.dart';

import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/order.dart';

String orderStatusLabel(AppLocalizations l, OrderStatus s) => switch (s) {
      OrderStatus.draft => l.ordersStatusDraft,
      OrderStatus.confirmed => l.ordersStatusConfirmed,
      OrderStatus.fulfilling => l.ordersStatusPreparing,
      OrderStatus.ready => l.ordersStatusReady,
      OrderStatus.dispatched => l.ordersStatusWay,
      OrderStatus.delivered => l.ordersStatusDelivered,
      OrderStatus.cancelled => l.ordersStatusCancelled,
    };

RqStatusTone orderStatusTone(OrderStatus s) => switch (s) {
      OrderStatus.fulfilling => RqStatusTone.warning,
      OrderStatus.confirmed || OrderStatus.ready || OrderStatus.dispatched => RqStatusTone.info,
      OrderStatus.delivered => RqStatusTone.positive,
      OrderStatus.draft || OrderStatus.cancelled => RqStatusTone.neutral,
    };

/// The button that moves an order to [to].
(String, IconData) orderMove(AppLocalizations l, OrderStatus to) => switch (to) {
      OrderStatus.confirmed => (l.ordersDoConfirm, Icons.check_rounded),
      OrderStatus.fulfilling => (l.ordersDoPrepare, Icons.inventory_2_outlined),
      OrderStatus.ready => (l.ordersDoReady, Icons.done_all_rounded),
      OrderStatus.dispatched => (l.ordersDoWay, Icons.local_shipping_outlined),
      _ => (l.ordersDoDelivered, Icons.task_alt_rounded),
    };

(String, IconData) orderChannel(AppLocalizations l, OrderChannel c) => switch (c) {
      OrderChannel.manual => (l.ordersChannelManual, Icons.edit_note_rounded),
      OrderChannel.pos => (l.ordersChannelPos, Icons.point_of_sale_outlined),
      OrderChannel.online => (l.ordersChannelOnline, Icons.language_rounded),
      OrderChannel.social => (l.ordersChannelSocial, Icons.forum_outlined),
      OrderChannel.whatsapp => (l.ordersChannelWhatsapp, Icons.chat_outlined),
    };

/// "2 × Coffee" per line.
String orderLine(OrderItem i) => '${formatNumber(i.quantity)} × ${isolateText(i.description)}';

/// Delivered closes the order for good, so it is asked first.
Future<bool> confirmMove(BuildContext context, OrderStatus to) async {
  if (to != OrderStatus.delivered) return true;
  final AppLocalizations l = AppLocalizations.of(context)!;
  return await RqDialog.confirm(
        context: context,
        title: l.ordersDeliveredAsk,
        message: l.ordersDeliveredNote,
        confirmLabel: l.ordersDoDelivered,
        cancelLabel: l.cancel,
      ) ??
      false;
}
