import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:raqimo/core/share/shared_inbox.dart';
import 'package:raqimo/core/shell/outside_entry.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';
import 'package:raqimo/features/workspace/presentation/cubit/workspace_cubits.dart';
import 'package:raqimo/l10n/app_localizations.dart';

import '../../support/screens.dart';

class _Workspace extends Cubit<OsState<WorkspaceSnapshot>> implements WorkspaceCubit {
  _Workspace() : super(const OsLoading<WorkspaceSnapshot>());
  void signIn(WorkRole role, Set<String> modules) => emit(OsLoaded<WorkspaceSnapshot>((
        access: WorkspaceAccess(role: role, businessName: 'Oak', modules: modules, writable: modules),
        today: const TodayCounters(<String, int>{}),
      )));
  void signOut() => emit(const OsLoading<WorkspaceSnapshot>());
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

class _Icon extends Fake implements QuickActions {
  late QuickActionHandler tap;
  List<String> items = <String>[];
  @override
  Future<void> initialize(QuickActionHandler handler) async => tap = handler;
  @override
  Future<void> setShortcutItems(List<ShortcutItem> all) async =>
      items = <String>[for (final ShortcutItem i in all) i.type];
}

class _Shared extends Fake implements SharedInbox {
  SharedFile? file;
  @override
  Future<SharedFile?> take() async {
    final SharedFile? f = file;
    file = null;
    return f;
  }
}

void main() {
  late _Workspace workspace;
  late _Icon icon;
  late _Shared shared;
  late ValueNotifier<Uri?> link;

  Future<void> start(WidgetTester tester) async {
    phone(tester);
    workspace = _Workspace();
    icon = _Icon();
    shared = _Shared();
    link = ValueNotifier<Uri?>(null);
    Widget page(GoRouterState s) =>
        Scaffold(body: Text('${s.uri}${s.extra is SharedFile ? ' with ${(s.extra! as SharedFile).path}' : ''}'));
    final GoRouter router = GoRouter(initialLocation: '/home', routes: <RouteBase>[
      for (final String p in <String>[
        '/home',
        '/invoices/new',
        '/expenses/new',
        '/posts',
        '/my-deliveries',
        '/messages'
      ])
        GoRoute(path: p, builder: (_, GoRouterState s) => page(s)),
    ]);
    addTearDown(() {
      router.dispose();
      link.dispose();
      workspace.close();
    });
    await tester.pumpWidget(BlocProvider<WorkspaceCubit>.value(
      value: workspace,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (_, Widget? child) =>
            OutsideEntry(router: router, link: link, inbox: shared, shortcuts: icon, child: child!),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the icon offers what this person may do, and nothing after signing out', (WidgetTester tester) async {
    await start(tester);
    expect(icon.items, isEmpty);
    workspace.signIn(WorkRole.owner, <String>{'invoices', 'expenses', 'attendance'});
    await tester.pumpAndSettle();
    expect(icon.items, <String>['/invoices/new', '/expenses/new', '/messages', '/attendance']);
    workspace.signOut();
    await tester.pumpAndSettle();
    expect(icon.items, isEmpty);
    workspace.signIn(WorkRole.courier, <String>{'attendance', 'deliveries'});
    await tester.pumpAndSettle();
    expect(icon.items, <String>['/attendance']);
  });

  testWidgets('a shortcut or link before sign-in waits, then opens once over Home', (WidgetTester tester) async {
    await start(tester);
    icon.tap('/invoices/new');
    await tester.pumpAndSettle();
    expect(find.text('/home'), findsOneWidget);
    workspace.signIn(WorkRole.owner, <String>{'invoices'});
    await tester.pumpAndSettle();
    expect(find.text('/invoices/new'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('/home'), findsOneWidget);
    workspace.signIn(WorkRole.owner, <String>{'invoices'});
    await tester.pumpAndSettle();
    expect(find.text('/home'), findsOneWidget);
  });

  testWidgets('a link opens the page of this role', (WidgetTester tester) async {
    await start(tester);
    link.value = Uri.parse('https://app.raqmio.com/app/ops-deliveries');
    workspace.signIn(WorkRole.courier, <String>{'deliveries'});
    await tester.pumpAndSettle();
    expect(find.text('/my-deliveries'), findsOneWidget);
  });

  testWidgets('a shared photo: receipt or post; a video is a post', (WidgetTester tester) async {
    await start(tester);
    shared.file = const SharedFile('/tmp/a.jpg', isVideo: false);
    workspace.signIn(WorkRole.owner, <String>{'expenses'});
    await tester.pumpAndSettle();
    expect(find.text('What is this photo?'), findsOneWidget);
    await tester.tap(find.text('Receipt for an expense'));
    await tester.pumpAndSettle();
    expect(find.text('/expenses/new with /tmp/a.jpg'), findsOneWidget);

    shared.file = const SharedFile('/tmp/b.mp4', isVideo: true);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('/posts with /tmp/b.mp4'), findsOneWidget);
  });

  testWidgets('who writes expenses but no posts is not asked', (WidgetTester tester) async {
    await start(tester);
    shared.file = const SharedFile('/tmp/a.jpg', isVideo: false);
    workspace.signIn(WorkRole.accountant, <String>{'expenses'});
    await tester.pumpAndSettle();
    expect(find.text('/expenses/new with /tmp/a.jpg'), findsOneWidget);
  });
}
