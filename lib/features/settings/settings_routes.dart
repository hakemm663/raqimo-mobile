import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/page_transition.dart';
import '../notifications/presentation/pages/notification_settings_page.dart';
import '../profile/presentation/pages/privacy_policy_page.dart';
import 'presentation/pages/checklists_page.dart';
import 'presentation/pages/currency_page.dart';
import 'presentation/pages/knowledge_page.dart';
import 'presentation/pages/security_page.dart';

/// The pages behind Settings. They open above the tab bar.
final List<RouteBase> settingsRoutes = <RouteBase>[
  _page('/settings/knowledge', const KnowledgePage()),
  _page('/settings/checklists', const ChecklistsPage()),
  _page('/settings/currency', const CurrencyPage()),
  _page('/settings/security', const SecurityPage()),
  _page('/settings/notifications', const NotificationSettingsPage()),
  _page('/settings/privacy', const PrivacyPolicyPage()),
];

GoRoute _page(String path, Widget child) => GoRoute(
      path: path,
      pageBuilder: (BuildContext context, GoRouterState state) =>
          fadeSlidePage(context: context, state: state, child: child),
    );
