import '../../features/workspace/domain/entities/workspace_entities.dart';

/// Every bottom tab. The order is the order of the router's shell branches, so
/// `tab.index` is the branch index.
enum AppTab {
  home('/home'),
  sales('/sales'),
  work('/work'),
  sell('/tab/sell'),
  messages('/tab/messages'),
  deals('/tab/deals'),
  deliveries('/tab/deliveries'),
  tasks('/tab/tasks'),
  attendance('/tab/attendance'),
  more('/more'),
  ai('/tab/ai');

  const AppTab(this.path);
  final String path;
}

/// What the Create button can start.
enum CreateAction {
  invoice('invoices', '/invoices/new'),
  expense('expenses', '/expenses/new'),
  proposal('proposals', '/proposals/new'),
  customer('customers', '/customers/new');

  const CreateAction(this.module, this.path);
  final String module;
  final String path;
}

/// The bottom tabs for this person. Employees get their own work first and
/// never the owner's Home, Sales or Work.
///
/// At most four and More. What does not fit is listed in More.
List<AppTab> tabsFor(WorkspaceAccess access) {
  final List<AppTab> wanted = switch (access.role) {
    WorkRole.courier => const <AppTab>[
        AppTab.deliveries,
        AppTab.tasks,
        AppTab.attendance,
      ],
    WorkRole.cashier => const <AppTab>[AppTab.sell, AppTab.attendance],
    WorkRole.sales => const <AppTab>[
        AppTab.home,
        AppTab.messages,
        AppTab.deals,
        AppTab.tasks,
        AppTab.attendance,
      ],
    WorkRole.staff => const <AppTab>[
        AppTab.home,
        AppTab.deals,
        AppTab.tasks,
        AppTab.attendance,
      ],
    WorkRole.owner || WorkRole.admin || WorkRole.accountant || WorkRole.viewer => const <AppTab>[
        AppTab.home,
        AppTab.sales,
        AppTab.ai,
        AppTab.work
      ],
  };
  return <AppTab>[
    ...wanted.where((AppTab tab) => _isOn(tab, access)).take(4),
    AppTab.more,
  ];
}

bool _isOn(AppTab tab, WorkspaceAccess access) => switch (tab) {
      AppTab.deliveries => access.showsTab('deliveries'),
      AppTab.deals => access.showsTab('crm'),
      AppTab.messages => access.answersChats,
      AppTab.sell => access.hasTill,
      AppTab.tasks => access.showsTab('tasks'),
      AppTab.attendance => access.showsTab('attendance'),
      AppTab.ai => access.showsTab('ai'),
      _ => true,
    };

/// What this person may create. Empty hides the Create button.
List<CreateAction> createActionsFor(WorkspaceAccess access) => <CreateAction>[
      for (final CreateAction a in CreateAction.values)
        if (access.showsCreate(a.module)) a,
    ];
