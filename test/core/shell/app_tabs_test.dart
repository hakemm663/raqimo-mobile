import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/core/shell/app_tabs.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';

// What GET /workspace/context returns per role (backend workspace.presets.ts).
const Map<WorkRole, Set<String>> _modules = <WorkRole, Set<String>>{
  WorkRole.owner: <String>{
    'dashboard',
    'invoices',
    'expenses',
    'customers',
    'tasks',
    'deliveries',
    'attendance',
    'reports',
    'ai',
    'team',
    'settings'
  },
  WorkRole.viewer: <String>{
    'dashboard',
    'invoices',
    'reports',
    'tasks',
    'attendance'
  },
  WorkRole.courier: <String>{'deliveries', 'tasks', 'attendance'},
  WorkRole.cashier: <String>{
    'customers',
    'products',
    'orders',
    'pos',
    'attendance'
  },
  WorkRole.sales: <String>{
    'customers',
    'invoices',
    'crm',
    'tasks',
    'attendance'
  },
};

WorkspaceAccess _as(WorkRole role, {Set<String>? writable}) => WorkspaceAccess(
    role: role,
    businessName: 'Demo',
    modules: _modules[role]!,
    writable: writable ?? _modules[role]!);

void main() {
  test('the owner gets Home, Sales, AI, Work and More', () {
    expect(tabsFor(_as(WorkRole.owner)), <AppTab>[
      AppTab.home,
      AppTab.sales,
      AppTab.ai,
      AppTab.work,
      AppTab.more,
    ]);
  });

  test('the AI tab is only for people who have the ai module', () {
    expect(tabsFor(_as(WorkRole.viewer)), isNot(contains(AppTab.ai)));
  });

  test('a courier starts on Deliveries and never sees the owner tabs', () {
    expect(tabsFor(_as(WorkRole.courier)), <AppTab>[
      AppTab.deliveries,
      AppTab.tasks,
      AppTab.attendance,
      AppTab.more,
    ]);
  });

  test('the backend role "cashier" is an employee, not a viewer', () {
    final WorkRole role = workRoleFrom('cashier');
    expect(role, WorkRole.cashier);
    expect(_as(role).isEmployee, isTrue);
    expect(tabsFor(_as(role)), isNot(contains(AppTab.sales)));
  });

  test('a cashier starts on Sell', () {
    expect(tabsFor(_as(WorkRole.cashier)),
        <AppTab>[AppTab.sell, AppTab.attendance, AppTab.more]);
  });

  test('a cashier sells even when the business type has no cashier module, as on the web', () {
    const WorkspaceAccess noPos = WorkspaceAccess(
        role: WorkRole.cashier,
        businessName: 'Demo',
        modules: <String>{'attendance'},
        writable: <String>{});
    expect(tabsFor(noPos).first, AppTab.sell);
  });

  test('sales get Messages, and five tabs at most', () {
    expect(tabsFor(_as(WorkRole.sales)),
        <AppTab>[AppTab.home, AppTab.messages, AppTab.deals, AppTab.tasks, AppTab.more]);
    expect(tabsFor(_as(WorkRole.courier)), isNot(contains(AppTab.messages)));
  });

  test('a switched-off module removes its tab', () {
    const WorkspaceAccess sales = WorkspaceAccess(
        role: WorkRole.sales,
        businessName: 'Demo',
        modules: <String>{'crm'},
        writable: <String>{});
    expect(tabsFor(sales), <AppTab>[AppTab.home, AppTab.messages, AppTab.deals, AppTab.more]);
  });

  test('Create lists only what this person may write', () {
    expect(
        createActionsFor(
            _as(WorkRole.cashier, writable: <String>{'customers', 'pos'})),
        <CreateAction>[CreateAction.customer]);
  });

  test('Create is hidden when there is nothing to create', () {
    expect(createActionsFor(_as(WorkRole.viewer, writable: <String>{'ai'})),
        isEmpty);
  });
}
