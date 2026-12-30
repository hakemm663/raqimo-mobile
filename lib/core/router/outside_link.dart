/// The page of the app for an address of the website, or null when it is not
/// one of ours. `https://app.raqmio.com/app/invoices?invoice=…` is what mails
/// and notifications carry.
///
/// Only the names below open something, and an id must look like one: a link
/// comes from outside and must not reach any other page.
String? pageForLink(Uri uri, {required bool isManager}) {
  if (uri.hasScheme && (!uri.isScheme('https') || uri.host != 'app.raqmio.com')) return null;
  final List<String> parts = uri.pathSegments.where((String s) => s.isNotEmpty).toList();
  if (parts.isEmpty || parts.first != 'app') return null;

  final String? invoice = uri.queryParameters['invoice'];
  final String section = parts.length > 1 ? parts[1] : 'home';
  if (section == 'invoices' && invoice != null && _id.hasMatch(invoice)) return '/invoice/$invoice';
  return switch (section) {
    'ai' => '/ai-chat',
    'approvals' || 'hr-approvals' => '/waiting',
    'live' => '/live',
    'workflows' => '/workflows',
    'invoices' => '/invoices',
    'customers' || 'crm-contacts' => '/customers',
    'products' => '/products',
    'expenses' => '/expenses',
    'reports' => '/reports',
    'accounts' => '/accounts',
    'proposals' => '/proposals',
    'crm-deals' || 'crm-overview' => '/deals',
    'crm-leads' => '/leads',
    'crm-followups' || 'crm-activities' => '/follow-ups',
    'crm-companies' => '/companies',
    'ops-orders' || 'ops-fulfillment' => '/orders',
    'ops-deliveries' || 'ops-tracking' => isManager ? '/deliveries' : '/my-deliveries',
    'ops-inventory' || 'ops-movements' => '/stock',
    'ops-purchasing' => '/purchasing',
    'kitchen' => '/kitchen',
    'tasks-my' || 'tasks-overview' || 'tasks-work' || 'tasks-boards' || 'tasks-calendar' => '/tasks',
    'tasks-projects' || 'projects' => '/projects',
    'hr-overview' || 'hr-attendance' => isManager ? '/attendance/manager' : '/attendance',
    'hr-leave' => isManager ? '/waiting' : '/attendance',
    'hr-employees' => '/team',
    'hr-shifts' => '/team/shifts',
    'social-inbox' => '/messages',
    'social-publishing' => '/posts',
    'social-channels' => '/channels',
    'settings-plan' => isManager ? '/subscription' : '/home',
    'settings-notifications' => '/settings/notifications',
    'settings-security' => '/settings/security',
    'settings-profile' => '/account',
    // A page only the website has.
    _ => '/home',
  };
}

final RegExp _id = RegExp(r'^[0-9a-fA-F-]{36}$');
