import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/page_transition.dart';
import '../attendance/presentation/pages/attendance_page.dart';
import '../deliveries/presentation/pages/deliveries_page.dart';
import '../hr/presentation/pages/employee_page.dart';
import '../hr/presentation/pages/shifts_page.dart';
import '../tasks/presentation/pages/task_detail_page.dart';
import '../tasks/presentation/pages/tasks_page.dart';
import '../team/presentation/pages/team_page.dart';
import '../team/presentation/pages/workplace_page.dart';
import '../workspace/presentation/pages/my_hr_page.dart';

/// Full-screen routes of the People features. They open above the tab bar, and
/// the router's sign-in and business checks already cover them.
final List<RouteBase> peopleRoutes = <RouteBase>[
  GoRoute(
    path: '/attendance',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const AttendancePage()),
  ),
  GoRoute(
    path: '/attendance/manager',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const AttendancePage(manager: true)),
  ),
  GoRoute(
    path: '/attendance/workplace',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const WorkplacePage()),
  ),
  GoRoute(
    path: '/deliveries',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const DeliveriesPage()),
  ),
  GoRoute(
    path: '/my-deliveries',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const DeliveriesPage(mine: true)),
  ),
  GoRoute(
    path: '/tasks',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const TasksPage()),
  ),
  GoRoute(
    path: '/tasks/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: TaskDetailPage(state.pathParameters['id']!)),
  ),
  GoRoute(
    path: '/my-hr',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const MyHrPage()),
  ),
  GoRoute(
    path: '/team',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const TeamPage()),
  ),
  GoRoute(
    path: '/team/shifts',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: const ShiftsPage()),
  ),
  GoRoute(
    path: '/team/:id',
    pageBuilder: (BuildContext context, GoRouterState state) =>
        fadeSlidePage(context: context, state: state, child: EmployeePage(state.pathParameters['id']!)),
  ),
  // Notifications about projects: their work is on the task board.
  GoRoute(path: '/projects', redirect: (_, __) => '/tasks'),
];
