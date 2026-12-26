import 'app_notification.dart';

/// A notification that just arrived live — through a foreground push or a
/// Supabase Realtime INSERT on `public.notifications`. Carries the routing
/// data keys the backend sends so a tap can open the exact record and the
/// right page can refresh.
///
/// Pure domain (no Flutter, no Firebase, no Supabase imports).
class LiveNotification {
  const LiveNotification({
    required this.id,
    required this.type,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.createdAt,
    this.route,
    this.businessId,
    this.invoiceId,
    this.invoiceNumber,
    this.entityId,
    this.action,
  });

  /// `notification_id` — the primary key of the inbox row. Used to dedupe the
  /// same event arriving twice (push AND Realtime).
  final String id;
  final String type;

  /// One of the backend routes: invoices, orders, deliveries, tasks, projects,
  /// leave, crm, leads, followups, inventory, proposals, expenses, budgets,
  /// billing, social, social-publishing, home. Null on older payloads.
  final String? route;
  final String? businessId;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String? invoiceId;
  final String? invoiceNumber;
  final String? entityId;
  final String? action;
  final DateTime createdAt;

  /// The inbox representation of this event, so a live arrival can be merged
  /// into the already-loaded list without a round trip.
  AppNotification toAppNotification() => AppNotification(
        id: id,
        type: type,
        titleEn: titleEn,
        titleAr: titleAr,
        bodyEn: bodyEn,
        bodyAr: bodyAr,
        createdAt: createdAt,
        route: route,
        invoiceId: invoiceId,
        invoiceNumber: invoiceNumber,
        entityId: entityId,
        action: action,
      );
}
