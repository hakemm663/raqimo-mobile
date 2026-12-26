import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/core/shell/app_shell.dart';
import 'package:raqimo/core/shell/app_tabs.dart';
import 'package:raqimo/core/shell/hub_page.dart';
import 'package:raqimo/core/theme/app_spacing.dart';
import 'package:raqimo/core/theme/app_theme.dart';
import 'package:raqimo/core/ui/ui.dart';
import 'package:raqimo/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:raqimo/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:raqimo/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:raqimo/features/workspace/domain/usecases/workspace_usecases.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations.dart';

const Set<String> _all = <String>{
  'dashboard', 'invoices', 'expenses', 'customers', 'products', 'deliveries',
  'tasks', 'attendance', 'team', 'reports', 'ai', 'settings', //
};
const WorkspaceAccess _owner = WorkspaceAccess(
    role: WorkRole.owner, businessName: 'Demo', modules: _all, writable: _all);
const WorkspaceAccess _courier = WorkspaceAccess(
    role: WorkRole.courier,
    businessName: 'Demo',
    modules: <String>{'deliveries', 'tasks', 'attendance'},
    writable: <String>{'deliveries', 'tasks', 'attendance'});

class _Fakes implements WorkspaceRepository, NotificationsRepository {
  _Fakes(this._who);
  final WorkspaceAccess _who;

  @override
  Future<Either<Failure, WorkspaceAccess>> access() async => right(_who);

  @override
  Future<Either<Failure, TodayCounters>> today() async =>
      right(const TodayCounters(<String, int>{
        'activeDeliveries': 1,
        'myOpenTasks': 3,
        'pendingLeave': 1,
        'lowStock': 2,
      }));

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnimplementedError('${i.memberName}');
}

final GlobalKey _shot = GlobalKey();
final List<String> _refreshed = <String>[];

Future<GoRouter> _pump(
  WidgetTester tester, {
  WorkspaceAccess who = _owner,
  String at = '/home',
  Size size = const Size(402, 874),
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.dark,
  double text = 1,
}) async {
  final bool notch = size.height > 700;
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
    ..padding = FakeViewPadding(top: notch ? 118 : 40, bottom: notch ? 68 : 0)
    ..viewPadding =
        FakeViewPadding(top: notch ? 118 : 40, bottom: notch ? 68 : 0);
  addTearDown(tester.view.reset);

  final GoRouter router = GoRouter(
    initialLocation: at,
    routes: <RouteBase>[
      GoRoute(
          path: '/ai-chat',
          builder: (_, __) => const Scaffold(body: Text('the chat'))),
      GoRoute(
          path: '/invoices/new',
          builder: (_, __) => const Scaffold(body: Text('new invoice form'))),
      StatefulShellRoute.indexedStack(
        builder: (_, __, StatefulNavigationShell shell) =>
            ShellFrame(shell: shell, access: who),
        branches: <StatefulShellBranch>[
          for (final AppTab tab
              in AppTab.values)
            StatefulShellBranch(routes: <RouteBase>[
              GoRoute(
                path: tab.path,
                builder: (_, __) => switch (tab) {
                  AppTab.work => const HubPage.work(),
                  AppTab.more => const HubPage.more(),
                  _ => Scaffold(
                      body: Builder(
                          builder: (BuildContext context) => RqRefresh(
                              onRefresh: () async => _refreshed.add(tab.name),
                              child: ListView(
                                padding: EdgeInsets.only(
                                    bottom: pageBottomPadding(context)),
                                children: <Widget>[
                                  Text('first line of ${tab.name}'),
                                  for (int i = 0; i < 40; i++)
                                    SizedBox(height: 40, child: Text('$i')),
                                  Text('last line of ${tab.name}'),
                                ],
                              )))),
                },
              ),
            ]),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  final _Fakes f = _Fakes(who);
  final WorkspaceCubit workspace =
      WorkspaceCubit(GetWorkspaceAccess(f), GetTodayCounters(f));
  final NotificationsCubit inbox = NotificationsCubit(
      GetNotifications(f),
      MarkNotificationRead(f),
      MarkAllNotificationsRead(f),
      RegisterPushDevice(f),
      UnregisterPushDevice(f),
      WatchPushes(f),
      WatchLiveNotifications(f),
      SetLiveNotifications(f),
      GetWorkspaceAccess(f),
      RequestPushPermission(f));
  addTearDown(workspace.close);
  addTearDown(inbox.close);
  await workspace.load();

  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<WorkspaceCubit>.value(value: workspace),
        BlocProvider<NotificationsCubit>.value(value: inbox),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
        darkTheme: AppTheme.dark.copyWith(platform: TargetPlatform.iOS),
        themeMode: mode,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        routerConfig: router,
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return router;
}

/// Saves what is on screen when SCREENS_DIR is set; otherwise does nothing.
Future<void> _save(WidgetTester tester, String name) async {
  final String? dir = Platform.environment['SCREENS_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final RenderRepaintBoundary box =
        _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await box.toImage(pixelRatio: 2);
    final ByteData? png =
        await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _loadFonts() async {
  if (Platform.environment['SCREENS_DIR'] == null) return;
  Future<void> load(String family, Iterable<String> files) {
    final FontLoader loader = FontLoader(family);
    for (final String f in files) {
      loader.addFont(
          File(f).readAsBytes().then((Uint8List b) => ByteData.sublistView(b)));
    }
    return loader.load();
  }

  const List<String> weights = <String>[
    'Regular',
    'Medium',
    'SemiBold',
    'Bold'
  ];
  await load('Plus Jakarta Sans',
      weights.map((String w) => 'assets/fonts/PlusJakartaSans-$w.ttf'));
  await load('Cairo', weights.map((String w) => 'assets/fonts/Cairo-$w.ttf'));
  final String? icons = Platform.environment['ICON_FONT'];
  if (icons != null) await load('MaterialIcons', <String>[icons]);
}

void main() {
  setUpAll(_loadFonts);

  for (final (String name, Size size, double text, Locale locale)
      in <(String, Size, double, Locale)>[
    ('a normal phone', const Size(402, 874), 1, const Locale('en')),
    (
      '320 px, large text, Arabic',
      const Size(320, 568),
      1.5,
      const Locale('ar')
    ),
  ]) {
    testWidgets('the last item scrolls clear of the full bar: $name',
        (WidgetTester tester) async {
      await _pump(tester, size: size, text: text, locale: locale);
      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      // Up a little: the bar is back at full size, its worst case.
      await tester.drag(find.byType(ListView), const Offset(0, 23));
      await tester.pumpAndSettle();
      expect(tester.widget<RqNavBar>(find.byType(RqNavBar)).compact, isFalse);
      expect(tester.getBottomLeft(find.text('last line of home')).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(RqNavBar)).dy + 8));
    });
  }

  testWidgets('the bar shrinks on the way down and grows back at the top',
      (WidgetTester tester) async {
    bool compact() => tester.widget<RqNavBar>(find.byType(RqNavBar)).compact;
    await _pump(tester);
    expect(compact(), isFalse);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(compact(), isTrue);
    await _save(tester, 'shell_compact_dark');
    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(compact(), isFalse);
  });

  testWidgets('AI is a tab: the bar stays', (WidgetTester tester) async {
    await _pump(tester);
    await tester.tap(find.bySemanticsLabel('AI'));
    await tester.pump(const Duration(milliseconds: 60));
    await _save(tester, 'shell_tab_opening');
    await tester.pumpAndSettle();
    expect(find.text('first line of ai'), findsOneWidget);
    expect(find.byType(RqNavBar).hitTestable(), findsOneWidget);
  });

  testWidgets('sliding shows the page to come, letting go opens it', (WidgetTester tester) async {
    await _pump(tester);
    final Offset from = tester.getCenter(find.bySemanticsLabel('Home'));
    final Offset to = tester.getCenter(find.bySemanticsLabel('AI'));
    final TestGesture finger = await tester.startGesture(from);
    for (int i = 0; i < 10; i++) {
      await finger.moveBy((to - from) / 10);
      await tester.pump(const Duration(milliseconds: 30));
    }
    await _save(tester, 'shell_sliding');
    expect(find.text('AI'), findsOneWidget);
    expect(find.text('first line of ai'), findsNothing);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('first line of ai'), findsOneWidget);
  });

  testWidgets('the open tab again: one tap to the top, two taps refresh only that page',
      (WidgetTester tester) async {
    _refreshed.clear();
    await _pump(tester);
    await tester.tap(find.bySemanticsLabel('Sales'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('first line of sales'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Sales'));
    await tester.pumpAndSettle();
    expect(find.text('first line of sales'), findsOneWidget);
    expect(_refreshed, isEmpty);
    await tester.tap(find.bySemanticsLabel('Sales'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.bySemanticsLabel('Sales'));
    await tester.pumpAndSettle();
    expect(_refreshed, <String>['sales']);
  });

  testWidgets('a courier lands on Deliveries, not the owner Home',
      (WidgetTester tester) async {
    await _pump(tester, who: _courier);
    expect(find.text('first line of deliveries'), findsOneWidget);
    expect(find.text('first line of home'), findsNothing);
    expect(find.bySemanticsLabel('Sales'), findsNothing);
  });

  testWidgets('Create opens a sheet over the bar and the form covers it',
      (WidgetTester tester) async {
    await _pump(tester, at: '/sales');
    await _save(tester, 'shell_sales_dark');
    await tester.tap(find.bySemanticsLabel('Create').first);
    await tester.pumpAndSettle();
    await _save(tester, 'shell_create_dark');
    expect(find.byType(RqNavBar).hitTestable(), findsNothing);
    expect(
        Material.maybeOf(tester.element(find.text('New invoice'))), isNotNull);

    await tester.tap(find.text('New invoice'));
    await tester.pumpAndSettle();
    expect(find.text('new invoice form'), findsOneWidget);
    expect(find.byType(RqNavBar).hitTestable(), findsNothing);
  });

  testWidgets('an employee finds customers under More, the owner does not',
      (WidgetTester tester) async {
    await _pump(tester,
        at: '/more',
        who: const WorkspaceAccess(
            role: WorkRole.sales,
            businessName: 'Demo',
            modules: <String>{'customers', 'tasks'},
            writable: <String>{}));
    expect(find.text('Customers'), findsOneWidget);
    await _pump(tester, at: '/more');
    expect(find.text('Customers'), findsNothing);
  });

  testWidgets('a shop without the cashier module still finds Cashiers and Stock',
      (WidgetTester tester) async {
    await _pump(tester,
        at: '/work',
        who: const WorkspaceAccess(
            role: WorkRole.owner,
            businessName: 'Demo',
            modules: <String>{'orders', 'inventory', 'deliveries', 'tasks'},
            writable: <String>{'orders', 'inventory'}));
    expect(find.text('Cashiers'), findsOneWidget);
    expect(find.text('Stock'), findsOneWidget);
    await _save(tester, 'work_owner_shop');
  });

  testWidgets('deals, leads and follow-ups are under Work for the owner, and a tab for sales',
      (WidgetTester tester) async {
    await _pump(tester,
        at: '/work',
        who: const WorkspaceAccess(
            role: WorkRole.owner, businessName: 'Demo', modules: <String>{'crm', 'tasks'}, writable: <String>{'crm'}));
    for (final String s in <String>['Messages', 'Deals', 'Leads', 'Follow-ups']) {
      expect(find.text(s), findsOneWidget);
    }
    const WorkspaceAccess sales = WorkspaceAccess(
        role: WorkRole.sales, businessName: 'Demo', modules: <String>{'crm', 'tasks', 'attendance'}, writable: <String>{'crm'});
    await _pump(tester, at: '/more', who: sales);
    for (final String s in <String>['Messages', 'Deals', 'Leads', 'Follow-ups']) {
      expect(find.bySemanticsLabel(RegExp(s)), findsWidgets); // in the bar or in the list
    }
    // Messages took its place in the bar.
    expect(find.text('Attendance & leave'), findsOneWidget);
  });

  testWidgets('proposals are under Work for the owner and in More for sales, only with the module', (WidgetTester tester) async {
    WorkspaceAccess who(WorkRole role, Set<String> modules) =>
        WorkspaceAccess(role: role, businessName: 'Demo', modules: modules, writable: const <String>{'proposals'});
    await _pump(tester, at: '/work', who: who(WorkRole.owner, <String>{'proposals', 'tasks'}));
    expect(find.text('Proposals'), findsOneWidget);
    await _pump(tester, at: '/more', who: who(WorkRole.sales, <String>{'proposals', 'crm', 'tasks'}));
    expect(find.text('Proposals'), findsOneWidget);
    await _pump(tester, at: '/work', who: who(WorkRole.owner, <String>{'tasks'}));
    expect(find.text('Proposals'), findsNothing);
  });

  testWidgets('tapping a tab opens it', (WidgetTester tester) async {
    await _pump(tester);
    await tester.tap(find.bySemanticsLabel('Work'));
    await tester.pumpAndSettle();
    expect(find.text('Team'), findsOneWidget);
  });

  testWidgets('Arabic, light', (WidgetTester tester) async {
    await _pump(tester,
        at: '/work', locale: const Locale('ar'), mode: ThemeMode.light);
    await _save(tester, 'shell_work_ar_light');
    expect(tester.takeException(), isNull);
  });

  testWidgets('iPhone SE with large text has no overflow',
      (WidgetTester tester) async {
    for (final String tab in <String>['/sales', '/work', '/more']) {
      await _pump(tester, at: tab, size: const Size(320, 568), text: 1.5);
      expect(tester.takeException(), isNull, reason: tab);
    }
    await _save(tester, 'shell_more_se_large');
  });
}
