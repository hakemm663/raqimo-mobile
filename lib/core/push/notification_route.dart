/// Pure mapping from a backend notification's data keys to an in-app path.
///
/// The backend sends high-priority pushes (and writes the same rows to
/// `public.notifications`) with these data keys: `type`, `route`,
/// `notification_id`, `business_id`, and when known `invoice_id`, `entity_id`,
/// `action`. This function turns `route` + the ids + the signed-in user's role
/// into the go_router path that opens the record.
///
/// Used by BOTH the push/banner tap handlers and the inbox-row tap, so the
/// routing is identical everywhere and testable without the widget tree.
///
/// A `route` with no page yet lands on `/notifications` (the inbox). Employees
/// land on their own page (e.g. a courier opens `/my-deliveries`, not the
/// owner's `/deliveries` list); [isManager] carries that distinction.
library;

/// `true` for an owner/admin, `false` for an employee. Set once the workspace
/// access is known (see [setCurrentUserIsManager]); read by the tap handlers.
/// Defaults to manager — most Raqimo accounts are owners, and the only cost of
/// a wrong guess before access loads is landing on the list view instead of
/// the "mine" view.
bool _isManager = true;

bool get currentUserIsManager => _isManager;

void setCurrentUserIsManager(bool value) => _isManager = value;

/// Travels beside the path when the person said yes in the notification. Never
/// in the path: a link from outside must not be able to approve.
const String approveExtra = 'approve';

/// The record a notification is about. Customer messages name it differently.
String? notificationEntityId(Map<String, dynamic> data) =>
    (data['entity_id'] ?? data['conversationId'] ?? data['toolCallId'] ?? data['commentId'] ?? data['post_id'])
        ?.toString();

/// What to do with it. News about posts names the tab of the page instead.
String? notificationAction(Map<String, dynamic> data) => (data['action'] ?? data['tab'])?.toString();

/// The page a notification is about. Cards of Raqimo AI name no page, only the
/// card that waits.
String? notificationPage(Map<String, dynamic> data) =>
    data['route']?.toString() ?? (data['toolCallId'] == null ? null : 'approvals');

/// Returns the go_router path for a notification, or `/notifications` when the
/// target has no page yet.
String notificationRoute({
  String? route,
  String? invoiceId,
  String? entityId,
  String? action,
  bool isManager = true,
}) {
  final String? inv = (invoiceId != null && invoiceId.isNotEmpty) ? invoiceId : null;

  switch (route) {
    case 'invoices':
      return inv != null ? '/invoice/$inv' : '/invoices';
    case 'deliveries':
      return isManager ? '/deliveries' : '/my-deliveries';
    case 'orders':
    case 'ops-orders':
      return entityId != null && entityId.isNotEmpty ? '/orders/$entityId' : '/orders';
    case 'tasks':
      return '/tasks';
    case 'projects':
      return '/projects';
    // Something waits for a yes or a no.
    case 'approvals':
      return entityId != null && entityId.isNotEmpty ? '/waiting?card=$entityId' : '/waiting';
    case 'leave' when action == 'decide_leave' && isManager:
      return entityId != null && entityId.isNotEmpty ? '/waiting?card=$entityId' : '/waiting';
    case 'leave':
    case 'attendance':
      return isManager ? '/attendance/manager' : '/attendance';
    case 'pos':
      return isManager ? '/pos/review' : '/pos/cashier';
    case 'inventory':
      return '/stock';
    case 'purchasing':
      return entityId != null && entityId.isNotEmpty ? '/purchasing/$entityId' : '/purchasing';
    case 'products':
      return '/products';
    case 'expenses':
      return '/expenses';
    case 'billing':
      return isManager ? '/subscription' : '/notifications';
    case 'home':
      return '/home';
    case 'crm':
      return entityId != null && entityId.isNotEmpty ? '/deals/$entityId' : '/deals';
    case 'leads':
      return entityId != null && entityId.isNotEmpty ? '/people/$entityId' : '/leads';
    case 'followups':
      return '/follow-ups';
    case 'proposals':
      return entityId != null && entityId.isNotEmpty ? '/proposals/$entityId' : '/proposals';
    case 'social':
      return entityId != null && entityId.isNotEmpty ? '/messages/$entityId' : '/messages';
    // A workflow that could not finish.
    case 'workflows' when isManager:
      return entityId != null && entityId.isNotEmpty ? '/workflows/runs/$entityId' : '/workflows';
    case 'budgets':
      return '/budgets';
    case 'recurring_invoices':
      return entityId != null && entityId.isNotEmpty ? '/recurring-invoices/$entityId' : '/recurring-invoices';
    case 'social-publishing' when action == 'comments':
      return entityId != null && entityId.isNotEmpty ? '/posts?tab=comments&comment=$entityId' : '/posts?tab=comments';
    case 'social-publishing' when action == 'results':
      return '/posts?tab=results';
    case 'social-publishing':
      return entityId != null && entityId.isNotEmpty ? '/posts?post=$entityId' : '/posts';
    case 'social-channels':
      return '/channels';
    default:
      // No route (older payloads carried only `invoice_id`), or an unknown
      // one: open the invoice when we have it, otherwise the inbox.
      return inv != null ? '/invoice/$inv' : '/notifications';
  }
}
