import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/live_view.dart';

/// Any of these changing is news for the live view.
const Set<String> liveRoutes = <String>{
  'social',
  'approvals',
  'workflows',
  'inventory',
  'orders',
  'ops-orders',
  'pos',
  'proposals',
  'projects',
  'deliveries',
  'invoices',
};

/// How a place is called, what its number counts, what waits there for a
/// person, and the list behind it.
({IconData icon, String name, String now, String need, String path}) placeLook(AppLocalizations l, Place p) =>
    switch (p) {
      Place.chat => (
          icon: Icons.forum_outlined,
          name: l.liveChat,
          now: l.liveToAnswer,
          need: l.liveToAnswer,
          path: '/messages'
        ),
      Place.approval => (
          icon: Icons.rule_rounded,
          name: l.liveApproval,
          now: l.liveToDecide,
          need: l.liveToDecide,
          path: '/waiting'
        ),
      Place.stock => (
          icon: Icons.warehouse_outlined,
          name: l.liveStock,
          now: l.liveReserved,
          need: l.flowRunFailed,
          path: '/stock'
        ),
      Place.packing => (
          icon: Icons.inventory_2_outlined,
          name: l.livePacking,
          now: l.livePackingNow,
          need: l.flowRunFailed,
          path: '/orders'
        ),
      Place.kitchen => (
          icon: Icons.soup_kitchen_outlined,
          name: l.liveKitchen,
          now: l.liveCooking,
          need: l.flowRunFailed,
          path: '/kitchen'
        ),
      Place.quote => (
          icon: Icons.request_quote_outlined,
          name: l.liveQuote,
          now: l.liveOpenQuotes,
          need: l.liveQuoteNeed,
          path: '/proposals'
        ),
      Place.workshop => (
          icon: Icons.handyman_outlined,
          name: l.liveWorkshop,
          now: l.liveMaking,
          need: l.flowRunFailed,
          path: '/orders'
        ),
      Place.work => (
          icon: Icons.folder_outlined,
          name: l.liveWork,
          now: l.liveRunning,
          need: l.liveLate,
          path: '/projects'
        ),
      Place.delivery => (
          icon: Icons.local_shipping_outlined,
          name: l.liveDelivery,
          now: l.liveOnTheWay,
          need: l.liveNotDelivered,
          path: '/deliveries'
        ),
      Place.money => (
          icon: Icons.payments_outlined,
          name: l.liveMoney,
          now: l.liveToCollect,
          need: l.liveOverdue,
          path: '/invoices'
        ),
    };

IconData moveIcon(MoveKind k) => switch (k) {
      MoveKind.message => Icons.chat_outlined,
      MoveKind.approval => Icons.rule_rounded,
      MoveKind.order => Icons.shopping_bag_outlined,
      MoveKind.quote => Icons.request_quote_outlined,
      MoveKind.project => Icons.folder_outlined,
      MoveKind.delivery => Icons.local_shipping_outlined,
      MoveKind.payment => Icons.payments_outlined,
    };

/// The record that moved, or the list it is on.
String movePath(AppLocalizations l, LiveMove m) => switch ((m.kind, m.recordId)) {
      (MoveKind.message, final String id) => '/messages/$id',
      (MoveKind.order, final String id) => '/orders/$id',
      (MoveKind.quote, final String id) => '/proposals/$id',
      _ => placeLook(l, m.to).path,
    };
